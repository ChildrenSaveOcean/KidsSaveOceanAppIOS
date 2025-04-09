//
//  WebViewProtocol.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/9/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import SwiftUI

protocol WebViewProtocol {
    var urlString: String { get set }
}

@MainActor
extension WebViewProtocol {

    var body: some View {
        WebIntegrationView(urlString: urlString).navigationBarHidden(true)
    }
}
