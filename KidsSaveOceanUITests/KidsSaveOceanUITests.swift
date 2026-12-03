//
//  KidsSaveOceanUITests.swift
//  KidsSaveOceanUITests
//
//  Created by Maria Soboleva on 5/17/18.
//  Copyright © 2018 KidsSaveOcean. All rights reserved.
//

import XCTest

// Regression guard for the incremental UIKit → SwiftUI migration: launch the
// app straight into the tab shell and walk every tab. Must stay green through
// every later phase.
//
// `@MainActor`: XCUITest's APIs (`XCUIApplication`, queries, `tap()`, `state`)
// are all main-actor-isolated, so the test that drives them must be too.
@MainActor
final class KidsSaveOceanUITests: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testAppLaunchesAndTabsAreReachable() {
        let app = XCUIApplication()
        // Skip onboarding via a UserDefaults override so we land on the tab bar.
        app.launchArguments += ["-onBoarding", "YES"]
        app.launch()

        let tabBar = app.tabBars.firstMatch
        XCTAssertTrue(tabBar.waitForExistence(timeout: 20), "Tab bar should appear after launch")

        let tabButtons = tabBar.buttons
        XCTAssertGreaterThanOrEqual(tabButtons.count, 2, "Expected multiple tabs in the shell")

        for index in 0..<tabButtons.count {
            let button = tabButtons.element(boundBy: index)
            if button.exists && button.isHittable {
                button.tap()
            }
        }

        XCTAssertEqual(app.state, .runningForeground, "App should still be running after walking the tabs")
    }
}
