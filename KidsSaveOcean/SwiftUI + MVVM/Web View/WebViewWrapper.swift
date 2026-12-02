//
//  WebViewWrapper.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/9/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import WebKit

/// `WKWebView` for SwiftUI. SwiftUI's own `WebView` needs iOS 26, so this
/// stays while the deployment target is iOS 17.
struct WebViewWrapper: UIViewRepresentable {

    let urlString: String
    let controller: WebController

    func makeUIView(context: Context) -> WKWebView {

        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.scrollView.bounces = false
        webView.allowsBackForwardNavigationGestures = true

        controller.attach(webView)
        load(urlString, in: webView)
        context.coordinator.loadedURLString = urlString

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {

        // A deep link (e.g. student resources) swaps the URL of a live tab.
        guard context.coordinator.loadedURLString != urlString else { return }
        context.coordinator.loadedURLString = urlString
        load(urlString, in: webView)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller)
    }

    private func load(_ urlString: String, in webView: WKWebView) {
        if let url = URL(string: urlString) {
            webView.load(URLRequest(url: url))
        }
    }

    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {

        let controller: WebController
        var loadedURLString: String?

        init(controller: WebController) {
            self.controller = controller
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            controller.syncNavigationState()
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            controller.syncNavigationState()
        }
    }
}
