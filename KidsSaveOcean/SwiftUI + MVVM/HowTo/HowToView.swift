//
//  HowToView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// The Dashboard and Home "How?" pages: what each page shows and which
/// buttons it has. Replaces the How-to scenes of `Dashboard.storyboard`.
enum HowToPage: Hashable {

    /// "Write a letter & spread the word" (letter tasks, Home letters card).
    case writeLetter
    /// "Feel Nobody's Listening?" (the protest task).
    case activist
    /// "Golden Rules of Protesting", opened from the activist page.
    case goldenRules

    /// What a page's button asks the host to do.
    enum Action: Hashable {
        case writeToWhere
        case writeAboutWhat
        case goldenRules
        case activistToolkit
    }

    struct PageButton: Hashable {
        let title: LocalizedStringKey
        let action: Action

        static func == (lhs: Self, rhs: Self) -> Bool { lhs.action == rhs.action }
        func hash(into hasher: inout Hasher) { hasher.combine(action) }
    }

    var imageName: String {
        switch self {
        case .writeLetter: "task2cover"
        case .activist: "task6cover"
        case .goldenRules: "golden_rules_cover"
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .writeLetter: "Write a letter & spread the word"
        case .activist: "Feel Nobody’s Listening?"
        case .goldenRules: "Golden Rules of Protesting"
        }
    }

    var subtitle: LocalizedStringKey? {
        switch self {
        case .activist: "March, Sit-in, Demonstrate!"
        case .writeLetter, .goldenRules: nil
        }
    }

    var buttons: [PageButton] {
        switch self {
        case .writeLetter:
            [PageButton(title: "Write to where?", action: .writeToWhere),
             PageButton(title: "Write about what?", action: .writeAboutWhat)]
        case .activist:
            [PageButton(title: "Golden rules", action: .goldenRules),
             PageButton(title: "Activist toolkit", action: .activistToolkit)]
        case .goldenRules:
            []
        }
    }
}

/// A How-to page: a cover image (about half the screen, under the
/// transparent navigation bar), a title, the text and the page's buttons.
/// Everything scrolls, so large text sizes keep the buttons reachable.
struct HowToView: View {

    let page: HowToPage
    /// Set by the route, which owns the navigation.
    var onAction: @MainActor (HowToPage.Action) -> Void = { _ in }

    @State private var viewportHeight: CGFloat = 0

    private static let titleColor = Color(red: 0.278, green: 0.298, blue: 0.325)
    private static let subtitleColor = Color(red: 0.290, green: 0.506, blue: 0.714)
    private static let textColor = Color(red: 0.333, green: 0.302, blue: 0.337)

    /// Like the storyboard: half the screen plus 20.5 points.
    private var imageHeight: CGFloat {
        viewportHeight > 0 ? viewportHeight / 2 + 20.5 : 320
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HeaderImage(name: page.imageName, height: imageHeight)

                VStack(spacing: 0) {
                    VStack(spacing: 2) {
                        Text(page.title)
                            .font(.custom("SFProDisplay-Semibold", size: 22, relativeTo: .title2))
                            .foregroundStyle(Self.titleColor)
                        if let subtitle = page.subtitle {
                            Text(subtitle)
                                .font(.custom("SFProDisplay-Semibold", size: 13, relativeTo: .footnote))
                                .foregroundStyle(Self.subtitleColor)
                        }
                    }
                    .multilineTextAlignment(.center)
                    .padding(.top, 15)

                    content
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 16)

                    if !page.buttons.isEmpty {
                        // Equal widths like the storyboard; full width once
                        // the text is too large for one line.
                        ViewThatFits(in: .horizontal) {
                            buttons.fixedSize(horizontal: true, vertical: false)
                            buttons
                        }
                        .padding(.top, 30)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .readableWidth()
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        // The whole screen's height (tab bar included), like the storyboard.
        .onGeometryChange(for: CGFloat.self) {
            $0.size.height + $0.safeAreaInsets.top + $0.safeAreaInsets.bottom
        } action: { viewportHeight = $0 }
        // The cover runs up under the status bar and the transparent
        // navigation bar with its back button, like the UIKit screens.
        .ignoresSafeArea(edges: .top)
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
    }

    private var buttons: some View {
        VStack(spacing: 14) {
            ForEach(page.buttons, id: \.self) { button in
                Button(button.title) { onAction(button.action) }
                    .buttonStyle(HowToButtonStyle())
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch page {
        case .writeLetter:
            description("Write your letter. Stamp, mail it, and enter in the tracker through the map. And invite friends and family to join this very, very real battle. We can raise an army.", size: 16)
        case .activist:
            description("Grownups have trouble changing. If you deeply feel the world must change faster to save the ocean and its creatures, multiply your activist impact by protesting.", size: 15)
        case .goldenRules:
            Text("""
                1) Only if your parents say it’s okay
                2) Only if it’s legal in your country
                3) Always and only peacefully
                4) Communicate a clear message & demands
                5) Use personal stories to get your message across
                6) Make signs, borrow a bullhorn
                7) 3 weeks before: notify other schools, environmental groups and kidssaveocean.com
                8) 3 days before: notify the press & remind others
                9) If there’s any trouble, leave immediately
                10) Stand up for what you believe in. Though you may be shy, have steel determination
                """)
                .font(.custom("SFProText-Semibold", size: 15, relativeTo: .subheadline))
                .foregroundStyle(.black)
                .padding(.bottom, 20)
        }
    }

    private func description(_ text: LocalizedStringKey, size: CGFloat) -> some View {
        DescriptionText(text: text, size: size)
            .foregroundStyle(Self.textColor)
    }
}

/// The page text in the system font the storyboard used, now following
/// Dynamic Type. Its own view so the scaling reads the capped text size.
private struct DescriptionText: View {

    let text: LocalizedStringKey
    let size: CGFloat
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        Text(text).font(.system(size: size * scale))
    }
}

/// The blue rounded buttons of the How-to pages: 51 points high, at least as
/// wide as on iPhone, filling the width the stack gives them.
private struct HowToButtonStyle: ButtonStyle {

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        configuration.label
            .font(.custom("SFProDisplay-Semibold", size: 17, relativeTo: .headline))
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(minWidth: 186, maxWidth: .infinity, minHeight: 51)
            .background(Color("KidSaveOcean Blue"), in: .rect(cornerRadius: 10))
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(.rect)
    }
}

#if DEBUG
#Preview("Write a letter") {
    HowToView(page: .writeLetter)
}

#Preview("Activist") {
    HowToView(page: .activist)
}

#Preview("Golden rules") {
    HowToView(page: .goldenRules)
}
#endif
