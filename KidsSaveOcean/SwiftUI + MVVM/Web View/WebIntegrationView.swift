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
    /// Runs each time the view appears (e.g. to clear tab notifications).
    var onAppear: () -> Void = {}

    @Environment(NetworkReachability.self) private var reachability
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
            ToolbarItemGroup(placement: .navigationBarLeading) {
                Button {
                    controller.perform(.goBack)
                } label: {
                    Image(systemName: "chevron.left")
                }
                .disabled(!controller.canGoBack)
            }

            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    controller.perform(.goForward)
                } label: {
                    Image(systemName: "chevron.right")
                }
                .disabled(!controller.canGoForward)
            }
        }
        .onChange(of: reachability.isConnected) { _, isConnected in
            if isConnected { controller.retryFailedLoad() }
        }
        .onAppear(perform: onAppear)
    }
}
