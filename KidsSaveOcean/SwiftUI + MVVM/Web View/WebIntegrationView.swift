//
//  WebIntegrationView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/9/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import SwiftUI

struct WebIntegrationView: View {

    let urlString: String
    /// Back and forward buttons in the navigation bar (when there is one).
    var showsHistoryButtons = true
    /// Notifications seen when the page appears (their badges go away).
    var clearing: [NotificationTarget] = []
    /// Set by a pushed page: Back leaves the screen when the page has no
    /// history of its own, and replaces the system back button.
    var onExit: (() -> Void)?

    @Environment(NetworkReachability.self) private var reachability
    @Environment(NotificationStore.self) private var notifications
    @State private var controller = WebController()

    var body: some View {
        VStack(spacing: 0) {
            if !reachability.isConnected {
                Image("No Internet")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            }

            ProgressView(value: controller.estimatedProgress)
                .frame(height: 3)
                .opacity(controller.estimatedProgress < 1 ? 1 : 0)

            WebViewWrapper(urlString: urlString, controller: controller)
        }
        .toolbar {
            if showsHistoryButtons {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button(action: goBack) {
                        Image(systemName: "chevron.left")
                    }
                    .disabled(!controller.canGoBack && onExit == nil)
                    .accessibilityLabel("Back")
                }

                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        controller.perform(.goForward)
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                    .disabled(!controller.canGoForward)
                    .accessibilityLabel("Forward")
                }
            }
        }
        .navigationBarBackButtonHidden(showsHistoryButtons && onExit != nil)
        .onChange(of: reachability.isConnected) { _, isConnected in
            if isConnected { controller.retryFailedLoad() }
        }
        .onAppear { notifications.clear(clearing) }
    }

    private func goBack() {
        if controller.canGoBack {
            controller.perform(.goBack)
        } else {
            onExit?()
        }
    }
}
