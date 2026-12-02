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
        controller.load(urlString)
        context.coordinator.loadedURLString = urlString

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {

        // A deep link (e.g. student resources) swaps the URL of a live tab.
        guard context.coordinator.loadedURLString != urlString else { return }
        context.coordinator.loadedURLString = urlString
        controller.load(urlString)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller)
    }

    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {

        let controller: WebController
        var loadedURLString: String?

        init(controller: WebController) {
            self.controller = controller
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            controller.navigationFinished()
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
            controller.navigationFailed(error)
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: any Error) {
            controller.navigationFailed(error)
        }

        /// Links with `target="_blank"` open in this web view, like the UIKit version.
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
            }
            return nil
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
            controller.syncNavigationState()
        }
    }
}
