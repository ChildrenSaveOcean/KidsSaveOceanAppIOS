//
//  ConfigurationTests.swift
//  KidsSaveOceanUnitTests
//
//  Created by Maria Soboleva on 7/03/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Testing
@testable import KidsSaveOcean

@Suite("Configuration server paths")
struct ConfigurationTests {

    @Test("ServerPath builds full https URLs from the base")
    func serverPathBuildsURL() {

        #expect(Configuration.ServerPath.studentresources.string
                == "https://pederhill.wixsite.com/kids-save-ocean/studentresources")
        #expect(Configuration.ServerPath.fatechanger_resources.string
                == "https://pederhill.wixsite.com/kids-save-ocean/fatechanger-resources")
        #expect(Configuration.ServerPath.action_alert.string
                == "https://pederhill.wixsite.com/kids-save-ocean/action-alert")
    }
}
