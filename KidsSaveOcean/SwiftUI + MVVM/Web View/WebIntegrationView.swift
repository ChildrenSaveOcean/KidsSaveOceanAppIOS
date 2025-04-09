//
//  WebIntegrationView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/9/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import WebKit
import Combine

struct WebIntegrationView: View {

    let urlString: String

    @State private var canGoBack = false
    @State private var canGoForward = false
    @State private var estimatedProgress: Double = 0
    @State private var isConnected = true

    // Combine publisher for web navigation commands
    private let navCommand = PassthroughSubject<WebNavigationCommand, Never>()

    var body: some View {
        VStack(spacing: 0) {
            if !isConnected {
                Image("No Internet")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            }

            ProgressView(value: estimatedProgress)
                .frame(height: 3)
                .opacity(estimatedProgress < 1 ? 1 : 0)

            WebViewWrapper(
                urlString: urlString,
                canGoBack: $canGoBack,
                canGoForward: $canGoForward,
                estimatedProgress: $estimatedProgress,
                navCommand: navCommand
            )
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarLeading) {
                Button(action: {
                    navCommand.send(.goBack)
                }) {
                    Image(systemName: "chevron.left")
                }.disabled(!canGoBack)
            }

            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button(action: {
                    navCommand.send(.goForward)
                }) {
                    Image(systemName: "chevron.right")
                }.disabled(!canGoForward)
            }
        }
        .onReceive(NetworkReachability.shared.$isConnected) { isConnected in
            self.isConnected = isConnected
        }
    }
}
