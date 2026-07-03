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
        return try FirebaseCoding
            .decodeCollection(HijackPolicy.self, from: data, path: FirebasePath.hijackPolicies)
            .map { key, policy in
                var policy = policy
                policy.id = key
                return policy
            }
    }

    func fetchLocations() async throws -> [HijackLocation] {

        guard let data = try await client.value(at: FirebasePath.hijackPolicyLocations) else { return [] }
        return try FirebaseCoding
            .decodeCollection(HijackLocation.self, from: data, path: FirebasePath.hijackPolicyLocations)
            .map { key, location in
                var location = location
                location.id = key
                return location
            }
    }

    func updateVotes(policyID: String, value: Int) async throws {

        let path = "\(FirebasePath.hijackPolicies)/\(policyID)/votes"
        let data = try FirebaseCoding.encode(value, path: path)
        try await client.setValue(data, at: path)
    }
}
