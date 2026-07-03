//
//  UserRepository.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 7/3/26.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation

// MARK: - UserRepository (node USERS/{uid})

struct UserRepository: Sendable {

    let client: FirebaseClientProtocol

    private func path(uid: String) -> String { "\(FirebasePath.users)/\(uid)" }

    /// Fetches the signed-in user. Returns `nil` when the node does not exist
    /// yet (first launch), so callers can fall back to a fresh `User`.
    func fetch(uid: String) async throws -> User? {

        let path = path(uid: uid)
        guard let data = try await client.value(at: path) else { return nil }
        return try FirebaseCoding.decode(User.self, from: data, path: path)
    }

    func save(_ user: User, uid: String) async throws {

        let path = path(uid: uid)
        let data = try FirebaseCoding.encode(user, path: path)
        try await client.setValue(data, at: path)
    }
}
