//
//  WebController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Observation
import WebKit

/// Navigation state and commands for one `WebViewWrapper`. The view owns it
/// with `@State`; the wrapper's coordinator attaches the `WKWebView` and keeps
/// the published state in sync.
@Observable
@MainActor
final class WebController {

    private(set) var canGoBack = false
    private(set) var canGoForward = false
    private(set) var estimatedProgress: Double = 0

    @ObservationIgnored private weak var webView: WKWebView?
    @ObservationIgnored private var progressObservation: NSKeyValueObservation?

    func attach(_ webView: WKWebView) {

        self.webView = webView
        progressObservation = webView.observe(\.estimatedProgress, options: [.initial, .new]) { [weak self] _, change in
            let progress = change.newValue ?? 0
            Task { @MainActor [weak self] in self?.estimatedProgress = progress }
        }
        syncNavigationState()
    }

    func perform(_ command: WebNavigationCommand) {

        guard let webView else { return }
        switch command {
        case .goBack:
            if webView.canGoBack { webView.goBack() }
        case .goForward:
            if webView.canGoForward { webView.goForward() }
        }
    }

    func syncNavigationState() {

        canGoBack = webView?.canGoBack ?? false
        canGoForward = webView?.canGoForward ?? false
    }
}
