//
//  UserDefaultsHelperTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
import Foundation
@testable import KidsSaveOcean

@Suite("UserDefaultsHelper", .serialized)
struct UserDefaultsHelperTests {

    @Test("a pending notification survives storage and is cleared once read")
    func forceShowingNotificationItem() throws {

        let date = Date(timeIntervalSince1970: 1_800_000_000)
        UserDefaultsHelper.forceShowingNotificationItem = NotificationItem(
            id: "msg-1", target: .newsAndMedia, link: "https://example.com", expirationDate: date
        )

        let item = try #require(UserDefaultsHelper.forceShowingNotificationItem)
        #expect(item.id == "msg-1")
        #expect(item.target == .newsAndMedia)
        #expect(item.link == "https://example.com")
        #expect(item.expirationDate == date)
        #expect(UserDefaultsHelper.forceShowingNotificationItem == nil)
    }
}
