//
//  HowToPageTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
@testable import KidsSaveOcean

@Suite("HowToPage")
struct HowToPageTests {

    @Test("each page keeps the buttons of its storyboard scene, in order")
    func buttons() {
        #expect(HowToPage.writeLetter.buttons.map(\.action) == [.writeToWhere, .writeAboutWhat])
        #expect(HowToPage.activist.buttons.map(\.action) == [.goldenRules, .activistToolkit])
        #expect(HowToPage.goldenRules.buttons.isEmpty)
    }

    @Test("each page uses its own cover image", arguments: [
        (HowToPage.writeLetter, "task2cover"),
        (HowToPage.activist, "task6cover"),
        (HowToPage.goldenRules, "golden_rules_cover")
    ])
    func coverImage(page: HowToPage, image: String) {
        #expect(page.imageName == image)
    }
}
