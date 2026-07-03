//
//  NetworkingErrorTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("Networking errors")
struct NetworkingErrorTests {

    @Test("decoding malformed data surfaces NetworkError.decodingFailed")
    func decodeFailureIsTyped() async throws {

        let client = FakeFirebaseClient(store: [
            "CAMPAIGNS": Fixtures.data(["camp_1": ["live": "not-a-bool"]])
        ])
        let repo = CampaignRepository(client: client)

        await #expect(throws: NetworkError.decodingFailed(path: "CAMPAIGNS")) {
            _ = try await repo.fetchCampaigns()
        }
    }
}
