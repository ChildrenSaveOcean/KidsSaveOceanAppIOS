//
//  ResourcesView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/9/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import SwiftUI

struct ResourcesView: View, TabViewProtocol, WebViewProtocol {
    static let tabIconImageName = "ResourcesTabItem"
    var urlString: String = Configuration.ServerPath.fatechanger_resources.string
}
