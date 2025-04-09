//
//  WebViewWrapper.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 4/9/25.
//  Copyright © 2025 KidsSaveOcean. All rights reserved.
//

import SwiftUI
import WebKit
import Combine

struct WebViewWrapper: UIViewRepresentable {

    let urlString: String
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool
    @Binding var estimatedProgress: Double

    let navCommand: PassthroughSubject<WebNavigationCommand, Never>

    func makeUIView(context: Context) -> WKWebView {

        let webView = WKWebView()
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.scrollView.bounces = false
        webView.allowsBackForwardNavigationGestures = true

        if let url = URL(string: urlString) {
            webView.load(URLRequest(url: url))
        }

        webView.addObserver(context.coordinator, forKeyPath: "estimatedProgress", options: .new, context: nil)

        context.coordinator.webView = webView
        context.coordinator.subscribeToCommands(navCommand)

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(canGoBack: $canGoBack, canGoForward: $canGoForward, estimatedProgress: $estimatedProgress)
    }

    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {

        @Binding var canGoBack: Bool
        @Binding var canGoForward: Bool
        @Binding var estimatedProgress: Double

        var cancellables = Set<AnyCancellable>()
        weak var webView: WKWebView?

        init(canGoBack: Binding<Bool>, canGoForward: Binding<Bool>, estimatedProgress: Binding<Double>) {
            _canGoBack = canGoBack
            _canGoForward = canGoForward
            _estimatedProgress = estimatedProgress
        }

        func subscribeToCommands(_ publisher: PassthroughSubject<WebNavigationCommand, Never>) {
            publisher
                .sink { [weak self] command in
                    guard let self = self, let webView = self.webView else { return }
                    switch command {
                    case .goBack:
                        if webView.canGoBack { webView.goBack() }
                    case .goForward:
                        if webView.canGoForward { webView.goForward() }
                    }
                }
                .store(in: &cancellables)
        }

        override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
            guard keyPath == "estimatedProgress", let webView = object as? WKWebView else { return }

            Task { @MainActor [weak self] in
                self?.estimatedProgress = webView.estimatedProgress
            }
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {

            canGoBack = webView.canGoBack
            canGoForward = webView.canGoForward
        }

        func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {

            canGoBack = webView.canGoBack
            canGoForward = webView.canGoForward
        }
    }
}
