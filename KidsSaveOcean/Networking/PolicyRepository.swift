//
//  PolicyRepository.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 7/3/26.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation

// MARK: - PolicyRepository (nodes HIJACK_POLICIES, HIJACK_POLICY_LOCATIONS)

struct PolicyRepository: Sendable {

    let client: FirebaseClientProtocol

    func fetchPolicies() async throws -> [HijackPolicy] {

        guard let data = try await client.value(at: FirebasePath.hijackPolicies) else { return [] }
        return try FirebaseCoding.decodeKeyedCollection(HijackPolicy.self, from: data, path: FirebasePath.hijackPolicies)
    }

    func fetchLocations() async throws -> [HijackLocation] {

        guard let data = try await client.value(at: FirebasePath.hijackPolicyLocations) else { return [] }
        return try FirebaseCoding.decodeKeyedCollection(HijackLocation.self, from: data, path: FirebasePath.hijackPolicyLocations)
    }

    func updateVotes(policyID: String, value: Int) async throws {

        let path = "\(FirebasePath.hijackPolicies)/\(policyID)/votes"
        let data = try FirebaseCoding.encode(value, path: path)
        try await client.setValue(data, at: path)
    }
}
