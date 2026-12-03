//
//  RouteDestination.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// The screen for a pushed `Route`, wired to the router (the navigation
/// the UIKit hosting controllers used to do).
struct RouteDestination: View {

    let route: Route

    @Environment(Router.self) private var router
    @Environment(CountriesStore.self) private var countriesStore

    var body: some View {
        switch route {
        case .howTo(let page):
            HowToView(page: page, onAction: openHowTo)
                .transparentNavigationBar()

        case .newPolicy:
            NewPolicyView(onOpen: openPolicyItem)
                .transparentNavigationBar()

        case .follow7Steps:
            Follow7StepsView()
                .transparentNavigationBar()

        case .multiplyImpact:
            MultiplyImpactView()
                .transparentNavigationBar()

        case .trackTheHijack:
            TrackTheHijackView(onSpread: { Sharing.shareApp() },
                               onUpdate: { router.push(.signUp) })
                .transparentNavigationBar()

        case .voteNow:
            VoteNowView(onVoted: { router.pop() })

        case .signUp:
            SignUpUpdateView(
                onLearnMore: { router.push(.web(.hijackPolicyVideo)) },
                onShare: {
                    Sharing.shareApp(text: "With this app (called FateChanger), kids might be able to force through environmental policies! Check it out...")
                }
            )

        case .web(let page):
            WebIntegrationView(
                urlString: page.urlString,
                showsHistoryButtons: page.showsHistoryButtons,
                clearing: page.clearedTargets,
                onExit: page.showsHistoryButtons ? { router.pop() } : nil
            )
            .toolbarBackground(Color.white, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)

        case .countryContacts:
            CountryContactsView(onSubmit: { router.push(.contactDetails(code: $0?.code)) })
                .navigationBarTitle("Country Contacts", color: .white)

        case .contactDetails(let code):
            ContactDetailsView(contact: code.flatMap(countriesStore.contact(code:)))
                .transparentNavigationBar()

        case .letterTracker:
            LetterTrackerView(onFinished: { router.finishLetter() })
                .navigationBarTitle("Letter Tracker", color: .black)
        }
    }

    private func openHowTo(_ action: HowToPage.Action) {
        switch action {
        case .writeToWhere: router.push(.countryContacts)
        case .writeAboutWhat: router.push(.web(.writeAboutWhat))
        case .goldenRules: router.push(.howTo(.goldenRules))
        case .activistToolkit: router.showStudentResources()
        }
    }

    private func openPolicyItem(_ item: NewPolicyItem) {
        switch item {
        case .howItWorks: router.push(.web(.hijackPolicyVideo))
        case .follow7Steps: router.push(.follow7Steps)
        case .vote: router.push(.voteNow)
        case .signUp: router.push(.signUp)
        case .multiplyImpact: router.push(.multiplyImpact)
        case .trackTheHijack: router.push(.trackTheHijack)
        }
    }
}

extension View {

    /// Content runs up under a see-through navigation bar (pictures at the
    /// top of a screen), like the UIKit app's navigation bar.
    func transparentNavigationBar() -> some View {
        toolbarBackground(.hidden, for: .navigationBar)
    }

    /// No frosted band where content scrolls under the navigation bar
    /// (iOS 26 and later), for pictures that run up under a see-through bar.
    @ViewBuilder
    func hidesTopScrollEdgeEffect() -> some View {
        if #available(iOS 26, *) {
            scrollEdgeEffectHidden(true, for: .top)
        } else {
            self
        }
    }

    /// The UIKit screens' title: SF Pro Text 20 in the given color.
    func navigationBarTitle(_ title: LocalizedStringKey, color: Color) -> some View {
        self
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .font(.custom("SFProText-Regular", size: 20, relativeTo: .headline))
                        .foregroundStyle(color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
            .transparentNavigationBar()
    }
}
