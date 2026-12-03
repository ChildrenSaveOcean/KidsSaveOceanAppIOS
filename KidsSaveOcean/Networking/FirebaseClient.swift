//
//  FirebaseClient.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
import FirebaseAuth
import FirebaseDatabase

enum NetworkError: Error, Equatable {
    case notAuthenticated
    case noData(path: String)
    case decodingFailed(path: String)
    case underlying(String)
}

/// One-shot Firebase access. Reads return JSON `Data` (or `nil` when the node
/// is absent); writes take JSON `Data`. Repositories own the model mapping.
protocol FirebaseClientProtocol: Sendable {

    func ensureAnonymousAuth() async throws -> String
    var currentUserID: String? { get async }
    func value(at path: String) async throws -> Data?
    func setValue(_ data: Data, at path: String) async throws
}

actor FirebaseClient: FirebaseClientProtocol {

    private lazy var database = Database.database().reference()
    private lazy var auth = Auth.auth()

    var currentUserID: String? {
        auth.currentUser?.uid
    }

    func ensureAnonymousAuth() async throws -> String {

        if let uid = auth.currentUser?.uid {
            return uid
        }
        do {
            let result = try await auth.signInAnonymously()
            return result.user.uid
        } catch {
            throw NetworkError.underlying(error.localizedDescription)
        }
    }

    func value(at path: String) async throws -> Data? {

        let ref = database.child(path)

        let snapshot: DataSnapshot = try await withCheckedThrowingContinuation { continuation in

            ref.observeSingleEvent(of: .value) { snapshot in
                continuation.resume(returning: snapshot)
            } withCancel: { error in
                continuation.resume(throwing: NetworkError.underlying(error.localizedDescription))
            }
        }

        guard snapshot.exists(), let value = snapshot.value, !(value is NSNull) else {
            return nil
        }

        do {
            return try JSONSerialization.data(withJSONObject: value, options: [.fragmentsAllowed])
        } catch {
            throw NetworkError.decodingFailed(path: path)
        }
    }

    func setValue(_ data: Data, at path: String) async throws {

        let jsonObject = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
        let ref = database.child(path)

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in

            ref.setValue(jsonObject) { error, _ in
                if let error = error {
                    continuation.resume(throwing: NetworkError.underlying(error.localizedDescription))
                } else {
                    continuation.resume(returning: ())
                }
            }
        }
    }
}

// MARK: - FirebaseKeyed

/// A model stored as a child of a Firebase collection node, whose identity is
/// the child key rather than a field in its payload. Repositories decode it with
/// `FirebaseCoding.decodeKeyedCollection`, which folds the key in.
protocol FirebaseKeyed: Decodable, Sendable {

    /// A copy of the model carrying its Firebase child key.
    func keyed(_ key: String) -> Self
}

// MARK: - FirebaseCoding

/// Shared JSON mapping used by repositories. Decoding failures surface as a
/// typed `NetworkError.decodingFailed` rather than a silent `nil`.
enum FirebaseCoding {

    static let decoder = JSONDecoder()
    static let encoder = JSONEncoder()

    static func decode<T: Decodable>(_ type: T.Type, from data: Data, path: String) throws -> T {

        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw NetworkError.decodingFailed(path: path)
        }
    }

    /// Firebase collection nodes are keyed dictionaries. Decode each child and
    /// hand back the (key, value) pairs so the repository can inject the key as
    /// the model's `id`/`code`.
    static func decodeCollection<T: Decodable>(_ type: T.Type, from data: Data, path: String) throws -> [(key: String, value: T)] {

        do {
            let dictionary = try decoder.decode([String: T].self, from: data)
            return dictionary.map { ($0.key, $0.value) }
        } catch {
            throw NetworkError.decodingFailed(path: path)
        }
    }

    /// Decodes a keyed collection and folds each Firebase child key into the
    /// model (`id` / `code`), so repositories return complete models.
    static func decodeKeyedCollection<T: FirebaseKeyed>(_ type: T.Type, from data: Data, path: String) throws -> [T] {
        try decodeCollection(type, from: data, path: path).map { $0.value.keyed($0.key) }
    }

    static func encode<T: Encodable>(_ value: T, path: String) throws -> Data {

        do {
            return try encoder.encode(value)
        } catch {
            throw NetworkError.decodingFailed(path: path)
        }
    }
}
