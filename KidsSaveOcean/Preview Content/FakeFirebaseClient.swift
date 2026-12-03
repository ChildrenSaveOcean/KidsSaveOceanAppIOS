//
//  FakeFirebaseClient.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation

#if DEBUG

/// In-memory `FirebaseClientProtocol` backed by JSON `Data` per path.
/// Used by unit tests and by SwiftUI previews (`AppEnvironment.preview()`).
/// Debug builds only.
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

    func value(at path: String) async throws -> Data? { lookup(path) }

    /// Stores `data` at `path` and, like Firebase's tree, mirrors the write
    /// into every stored ancestor node so a later parent read sees it.
    func setValue(_ data: Data, at path: String) async throws {

        store[path] = data
        guard let newValue = decode(data) else { return }

        let components = Self.components(of: path)
        for depth in stride(from: components.count - 1, to: 0, by: -1) {
            let ancestor = components[..<depth].joined(separator: "/")
            guard let ancestorData = store[ancestor], let tree = decode(ancestorData) else { continue }
            let updated = Self.setting(newValue, at: Array(components[depth...]), in: tree)
            if let encoded = encode(updated) { store[ancestor] = encoded }
        }
    }

    /// Test helper: read back raw data written by a repository.
    func rawValue(at path: String) -> Data? { lookup(path) }

    // MARK: - Tree helpers

    /// The value at `path`, or the matching child of its nearest stored ancestor.
    private func lookup(_ path: String) -> Data? {

        if let data = store[path] { return data }

        let components = Self.components(of: path)
        for depth in stride(from: components.count - 1, to: 0, by: -1) {
            let ancestor = components[..<depth].joined(separator: "/")
            guard let ancestorData = store[ancestor] else { continue }
            guard let tree = decode(ancestorData) else { return nil }
            var node: Any = tree
            for key in components[depth...] {
                guard let child = (node as? [String: Any])?[key] else { return nil }
                node = child
            }
            return encode(node)
        }
        return nil
    }

    private static func components(of path: String) -> [String] {
        path.split(separator: "/").map(String.init)
    }

    private static func setting(_ value: Any, at keys: [String], in tree: Any) -> Any {

        guard let key = keys.first else { return value }
        var dict = tree as? [String: Any] ?? [:]
        dict[key] = setting(value, at: Array(keys.dropFirst()), in: dict[key] ?? [String: Any]())
        return dict
    }

    private func decode(_ data: Data) -> Any? {
        try? JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)
    }

    private func encode(_ value: Any) -> Data? {
        try? JSONSerialization.data(withJSONObject: value, options: .fragmentsAllowed)
    }
}

#endif
