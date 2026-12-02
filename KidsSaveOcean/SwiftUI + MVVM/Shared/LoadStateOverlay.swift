//
//  LoadStateOverlay.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// Covers content with a blur while a store's first load is running, and
/// offers a retry when it failed. Hidden once loaded.
struct LoadStateOverlay: ViewModifier {

    let state: LoadState
    let retry: () async -> Void

    func body(content: Content) -> some View {
        content.overlay {
            if !state.isLoaded {
                ZStack {
                    Rectangle().fill(.regularMaterial)
                    switch state {
                    case .failed:
                        VStack(spacing: 12) {
                            Text("Couldn't load. Check your connection and try again.")
                                .multilineTextAlignment(.center)
                            Button("Try Again") {
                                Task { await retry() }
                            }
                            .buttonStyle(.borderedProminent)
                        }
                        .padding(40)
                    case .idle, .loading, .loaded:
                        ProgressView()
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(.default, value: state)
    }
}

extension View {

    /// Shows loading and failure states of a store load on top of the view.
    func loadStateOverlay(_ state: LoadState, retry: @escaping () async -> Void) -> some View {
        modifier(LoadStateOverlay(state: state, retry: retry))
    }
}
