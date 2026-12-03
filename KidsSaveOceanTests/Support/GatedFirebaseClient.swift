//
//  GatedFirebaseClient.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
@testable import KidsSaveOcean

/// Wraps `FakeFirebaseClient` so tests can hold reads in flight.
///
/// Every `value(at:)` call is counted. While the gate is held, reads suspend
/// until `release()`, so a test can assert a store's state mid-request and
/// check how many requests concurrent callers actually made.
actor GatedFirebaseClient: FirebaseClientProtocol {

    struct ReadError: Error, Equatable {}

    private let base: FakeFirebaseClient
    private var isHeld = false
    private var failsReads = false
    private var heldReads: [CheckedContinuation<Void, Never>] = []
    private var readCounts: [String: Int] = [:]
    private var readWaiters: [(path: String, count: Int, continuation: CheckedContinuation<Void, Never>)] = []

    init(base: FakeFirebaseClient) {
        self.base = base
    }

    // MARK: - Test controls

    /// Reads from now on suspend until `release()`.
    func hold() { isHeld = true }

    /// Lets held and future reads through.
    func release() {
        isHeld = false
        let held = heldReads
        heldReads = []
        held.forEach { $0.resume() }
    }

    /// Reads from now on throw `ReadError` (after passing the gate).
    func failReads(_ fail: Bool = true) { failsReads = fail }

    /// How many times `path` has been read.
    func readCount(at path: String) -> Int { readCounts[path, default: 0] }

    /// Suspends until `path` has been read at least `count` times in total.
    /// A held read counts as soon as it arrives.
    func waitForReads(at path: String, count: Int = 1) async {
        if readCount(at: path) >= count { return }
        await withCheckedContinuation { readWaiters.append((path, count, $0)) }
    }

    // MARK: - FirebaseClientProtocol

    var currentUserID: String? {
        get async { await base.currentUserID }
    }

    func ensureAnonymousAuth() async throws -> String {
        try await base.ensureAnonymousAuth()
    }

    func value(at path: String) async throws -> Data? {

        readCounts[path, default: 0] += 1
        let reached = readWaiters.filter { $0.path == path && readCount(at: path) >= $0.count }
        readWaiters.removeAll { $0.path == path && readCount(at: path) >= $0.count }
        reached.forEach { $0.continuation.resume() }

        if isHeld {
            await withCheckedContinuation { heldReads.append($0) }
        }
        if failsReads { throw ReadError() }
        return try await base.value(at: path)
    }

    func setValue(_ data: Data, at path: String) async throws {
        try await base.setValue(data, at: path)
    }
}
