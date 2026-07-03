//
//  FakeFirebaseClient.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
@testable import KidsSaveOcean

actor FakeFirebaseClient: FirebaseClientProtocol {

    private var store: [String: Data]
    private var uid: String?

    init(store: [String: Data] = [:], uid: String? = "test-uid") {

        self.store = store
        self.uid = uid
    }

    var currentUserID: String? { uid }

    func ensureAnonymousAuth() async throws -> String {

        if let uid { return uid }

        let newUID = "anon-uid"
        uid = newUID
        return newUID
    }

    func value(at path: String) async throws -> Data? { store[path] }

    func setValue(_ data: Data, at path: String) async throws { store[path] = data }

    /// Test helper: read back raw data written by a repository.
    func rawValue(at path: String) -> Data? { store[path] }
}
