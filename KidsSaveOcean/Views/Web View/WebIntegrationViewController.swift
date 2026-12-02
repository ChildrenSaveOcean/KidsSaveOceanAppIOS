//
//  WebIntegrationViewController.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 2/8/19.
//  Copyright © 2019 KidsSaveOcean. All rights reserved.
//

import UIKit
import WebKit

class WebIntegrationViewController: UIViewController {

    var hideNavigationBarByDefault: Bool { return webView.url?.host?.lowercased().hasPrefix(Configuration.serverPathBase) ?? false }
    var originalWebUrlString: String { return webUrlString }

    private var reachability: NetworkReachability { AppEnvironment.current.reachability }
    private var appliedConnection: Bool?
    private var canPopViewController: Bool {
        return (webView.canGoBack == true) || (navigationController?.viewControllers.first != self)
    }

    var webUrlString: String = "" {
        didSet(oldValue) {
            
            if webUrlString.isEmpty { return }

            if reachability.isConnected {
                loadPage()
            }
        }
    }

    lazy var webView = { () -> WKWebView in

        let webConfiguration = WKWebViewConfiguration()
        let wV = WKWebView(frame: view.bounds, configuration: webConfiguration)
        wV.isOpaque = true
        wV.backgroundColor = .white
        wV.scrollView.bounces = false
        wV.clearsContextBeforeDrawing = true
        wV.loadHTMLString("", baseURL: nil)
        return wV
    }()

    lazy var progressBarView = { () -> UIProgressView in

        let pV = UIProgressView(progressViewStyle: .default)
        pV.tintColor = .kidsSaveOceanBlue
        return pV
    }()

    lazy var backButton = UIBarButtonItem(image: #imageLiteral(resourceName: "chevron-back"), style: .plain, target: self, action: #selector(goBack))
    lazy var forwardButton = UIBarButtonItem(image: #imageLiteral(resourceName: "chevron"), style: .plain, target: self, action: #selector(goForward))

    private lazy var noInternetConnectionImageView: UIImageView = { () -> UIImageView in

        let imageView = UIImageView(image: #imageLiteral(resourceName: "No Internet"))
        var frame = self.webView.frame
        if let newHeight = self.tabBarController?.tabBar.frame.height {
            frame.size.height -= newHeight
        }
        imageView.frame = frame
        imageView.contentMode = .scaleToFill
        return imageView
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.backgroundColor = .white

        webView.uiDelegate = self
        webView.navigationDelegate = self
        webView.scrollView.bounces = false

        view.addSubview(webView)

        setNavigationButtons()
        navigationController?.setStatusBarColor(UIColor.white)

        observeNetworkChanges()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        webUrlString = originalWebUrlString
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        webUrlString = ""
    }

    private func observeNetworkChanges() {

        trackObservation(self) { controller in
            let isConnected = controller.reachability.isConnected
            guard isConnected != controller.appliedConnection else { return }
            controller.appliedConnection = isConnected

            controller.showInternetConnectionStatus(is: isConnected)

            if isConnected {
                controller.loadPage()
            }
        }
    }

    // swiftlint:disable block_based_kvo
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {

        guard keyPath == "estimatedProgress" else { return }

        let progress = Float(webView.estimatedProgress)
        if progress < 1 {
            progressBarView.alpha = 1
            progressBarView.progress = Float(webView.estimatedProgress)
        } else {
            progressBarView.alpha = 0
            progressBarView.progress = 0
        }

    }
    // swiftlint:enable block_based_kvo
    
    @objc func goBack() {

        if webView.canGoBack {
           webView.goBack()
        } else if canPopViewController {
            navigationController?.popViewController(animated: true)
        }
    }

    @objc func goForward() {
        webView.goForward()
    }
    
    func checkNavigationButtons() {

        navigationController?.navigationBar.isHidden = hideNavigationBarByDefault

        view.setNeedsLayout()
        view.layoutIfNeeded()
        
        var canGoBack = webView.canGoBack || canPopViewController
        backButton.isEnabled = canGoBack ? true : false
        forwardButton.isEnabled =  webView.canGoForward ? true : false
    }
    
    private final func showInternetConnectionStatus(is on: Bool) {

        if on {

            navigationController?.setStatusBarColor(.white)
            noInternetConnectionImageView.removeFromSuperview()
            backButton.isEnabled = true

        } else {

            navigationController?.navigationBar.isHidden = false
            navigationController?.setStatusBarColor(.clear)
            view.addSubview(noInternetConnectionImageView)
            backButton.isEnabled = false

        }
    }

    private final func loadPage() {

        let frame = navigationController?.navigationBar.frame ?? CGRect(x: 0, y: 0, width: view.bounds.width, height: 0)
        let y = max(frame.origin.y + frame.height, frame.height)
        progressBarView.frame = CGRect(x: 0, y: y, width: view.bounds.width, height: 5)
        progressBarView.autoresizingMask = [.flexibleWidth]
        view.addSubview(progressBarView)

        webView.addObserver(self, forKeyPath: #keyPath(WKWebView.estimatedProgress), options: .new, context: nil)
        if let myURL = URL(string: webUrlString) {
            let myRequest = URLRequest(url: myURL)
            webView.load(myRequest)
        }
    }

    func refreshView() {
        webUrlString = originalWebUrlString
    }
    
    func setNavigationButtons() {

        backButton.isEnabled = false
        navigationItem.leftBarButtonItem = backButton
        forwardButton.isEnabled = false
        navigationItem.rightBarButtonItem = forwardButton
    }
}

extension WebIntegrationViewController: WKUIDelegate {

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {

        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }
}

extension WebIntegrationViewController: WKNavigationDelegate {

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        checkNavigationButtons()
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        checkNavigationButtons()
    }
}
