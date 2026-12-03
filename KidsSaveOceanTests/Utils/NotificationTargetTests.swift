//
//  NotificationTargetTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
@testable import KidsSaveOcean

@Suite("NotificationTarget mapping")
struct NotificationTargetTests {

    @Test("maps known strings")
    func knownStrings() {

        #expect(NotificationTarget.getTargetFromString("ActionAlert") == .actionAlert)
        #expect(NotificationTarget.getTargetFromString("PolicyChange") == .policyChange)
        #expect(NotificationTarget.getTargetFromString("NewsAndMedia") == .newsAndMedia)
        #expect(NotificationTarget.getTargetFromString("NewHighScore") == .newHighScore)
        #expect(NotificationTarget.getTargetFromString("SignatureCampaign") == .signatureCampaign)
    }

    @Test("falls back to .unknown")
    func unknownStrings() {

        #expect(NotificationTarget.getTargetFromString(nil) == .unknown)
        #expect(NotificationTarget.getTargetFromString("") == .unknown)
        #expect(NotificationTarget.getTargetFromString("NotARealTarget") == .unknown)
    }
}
