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
    /// The last request that failed (e.g. while offline), to retry later.
    @ObservationIgnored private var failedURL: URL?
    @ObservationIgnored private var requestedURL: URL?

    func attach(_ webView: WKWebView) {

        self.webView = webView
        progressObservation = webView.observe(\.estimatedProgress, options: [.initial, .new]) { [weak self] _, change in
            let progress = change.newValue ?? 0
            Task { @MainActor [weak self] in self?.estimatedProgress = progress }
        }
        syncNavigationState()
    }

    func load(_ urlString: String) {

        guard let url = URL(string: urlString) else { return }
        requestedURL = url
        failedURL = nil
        webView?.load(URLRequest(url: url))
    }

    /// Loads the failed page again; does nothing if nothing failed.
    func retryFailedLoad() {

        guard let url = failedURL ?? (webView?.url == nil ? requestedURL : nil) else { return }
        failedURL = nil
        webView?.load(URLRequest(url: url))
    }

    func navigationFailed(_ error: Error) {
        failedURL = (error as NSError).userInfo[NSURLErrorFailingURLErrorKey] as? URL ?? webView?.url ?? requestedURL
    }

    func navigationFinished() {
        failedURL = nil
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
