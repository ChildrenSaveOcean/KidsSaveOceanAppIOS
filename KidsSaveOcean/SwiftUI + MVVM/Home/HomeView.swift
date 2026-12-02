//
//  HomeView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// The cards on the Home tab, in order.
enum HomeItem: Int, CaseIterable, Identifiable {
    case news
    case letters
    case policy
    case dashboard
    case map
    case shareLikeABoss

    var id: Int { rawValue }

    var imageName: String {
        switch self {
        case .news: "theWavEs"
        case .letters: "homePic2"
        case .policy: "Imagery"
        case .dashboard: "dashboardCopyForHomeScreenPic"
        case .map: "mapForCampaign"
        case .shareLikeABoss: "Share_like_a_boss"
        }
    }

    var title: String {
        switch self {
        case .news: "Activism News - Keep Updated!"
        case .letters: "Write Letters, Multiply Impact"
        case .policy: "Create New Environmental Policy"
        case .dashboard: "Your Activist Dashboard"
        case .map: "Letter Campaigns, Initiatives, Activism"
        case .shareLikeABoss: "Tips to share like a Boss"
        }
    }

    var subtitle: String {
        switch self {
        case .news: "CORONA ENDANGERS CLIMATE PROGRESS"
        case .letters: "DEMAND PROTECTION OF OUR PLANET"
        case .policy: "PLASTIC & CLIMATE EMERGENCIES"
        case .dashboard: "LIGHT IT UP"
        case .map: "WATCH YOUTH IMPACT SPREAD"
        case .shareLikeABoss: "CALL OUT TO THE PACK"
        }
    }

    /// Light artwork needs black text.
    var hasDarkText: Bool {
        self == .policy || self == .map
    }

    /// Notification targets that put a badge on this card.
    var badgeTargets: [NotificationTarget] {
        switch self {
        case .news: [.newsAndMedia, .policyChange]
        case .dashboard: [.actionAlert]
        case .map: [.newHighScore]
        case .letters, .policy, .shareLikeABoss: []
        }
    }

    /// Every target any Home card badges.
    static var allBadgeTargets: [NotificationTarget] {
        allCases.flatMap(\.badgeTargets)
    }
}

/// The Home tab: a column of picture cards that lead to the app's sections.
/// Navigation stays with the UIKit host until the app has a SwiftUI router
/// (phase 7), so taps go out through `onSelect`.
struct HomeView: View {

    let badges: NotificationBadges
    var onSelect: @MainActor (HomeItem) -> Void = { _ in }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(HomeItem.allCases) { item in
                    Button { onSelect(item) } label: {
                        HomeCard(item: item, showsBadge: item.badgeTargets.contains(where: badges.isActive))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .readableWidth()
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .background(Color(uiColor: .backgroundGray).ignoresSafeArea())
        .environment(\.colorScheme, .light)
    }
}

/// One Home card: artwork with a small caps subtitle and a title on top.
private struct HomeCard: View {

    let item: HomeItem
    let showsBadge: Bool

    var body: some View {
        // The ZStack takes the taller of the artwork's aspect height and the
        // text, so large text grows the card instead of being cut off.
        ZStack(alignment: .topLeading) {
            Color.clear
                .aspectRatio(343.0 / 140.0, contentMode: .fit)

            VStack(alignment: .leading, spacing: 0) {
                // caption2 and title2 are the old 11 and 22 point sizes, but
                // follow the user's text size; the card grows to fit.
                Text(item.subtitle)
                    .font(.caption2)
                Text(item.title)
                    .font(.title2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(item.hasDarkText ? Color.black : Color(uiColor: .backgroundWhite))
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.top, 18)
            .padding(.leading, 16)
            .padding(.trailing, 20)
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            Image(item.imageName)
                .resizable()
                .scaledToFill()
                .accessibilityHidden(true)
        }
        .clipShape(.rect(cornerRadius: 15))
        .overlay(alignment: .topTrailing) {
            if showsBadge {
                NotificationBadgeDot()
                    .padding(.top, 5)
                    .padding(.trailing, 10)
            }
        }
        .contentShape(.rect(cornerRadius: 15))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

#if DEBUG

#Preview("Home, high score badge") {
    let badges = NotificationBadges(isActual: { $0 == .newHighScore }, clearStored: { _ in })
    badges.refresh(HomeItem.allBadgeTargets)
    return HomeView(badges: badges)
}

#endif
