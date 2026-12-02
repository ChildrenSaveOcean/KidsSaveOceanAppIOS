//
//  NewPolicyView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// The rows of "Create New Environmental Policy!", in order.
enum NewPolicyItem: CaseIterable, Hashable {
    case howItWorks
    case follow7Steps
    case vote
    case signUp
    case multiplyImpact
    case trackTheHijack

    /// Title and artwork of an image row (all but Track the Hijack).
    var title: LocalizedStringKey {
        switch self {
        case .howItWorks: "How does it work?"
        case .follow7Steps: "Follow these 7 Steps"
        case .vote: "Vote now on a policy we'll push"
        case .signUp: "Sign Up and update signatures"
        case .multiplyImpact: "Multiply your Impact"
        case .trackTheHijack: "Track the Hijack"
        }
    }

    var imageName: String {
        switch self {
        case .howItWorks: "How"
        case .follow7Steps: "Follow"
        case .vote: "Vote"
        case .signUp: "SignUp"
        case .multiplyImpact: "Multiply"
        case .trackTheHijack: "Track"
        }
    }
}

/// "Create New Environmental Policy!": the Youth Citizen Initiative Hijack
/// Headquarters. A banner, the title and one image row per step; the UIKit
/// host opens the rows. Replaces `CreateNewEnvironmentPolicyViewController`.
struct NewPolicyView: View {

    /// Set by the UIKit host, which owns the navigation.
    var onOpen: @MainActor (NewPolicyItem) -> Void = { _ in }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HeaderImage(name: "stepsbg", height: 150)

                VStack(spacing: 0) {
                    Text("Create New Environmental Policy!")
                        .font(.custom("SFProDisplay-Semibold", size: 22, relativeTo: .title2))
                        .foregroundStyle(Color.policyTitle)
                    Text("Youth Citizen Initiative Hijack Headquarters")
                        .font(.custom("SFProDisplay-Semibold", size: 13, relativeTo: .footnote))
                        .foregroundStyle(Color.policySubtitle)
                        .padding(.vertical, 6)
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 10)
                .padding(.top, 10)
                .padding(.bottom, 4)
                .frame(maxWidth: .infinity)
                .background(Color.white)

                VStack(spacing: 9) {
                    ForEach(NewPolicyItem.allCases, id: \.self) { item in
                        Button { onOpen(item) } label: {
                            NewPolicyRow(item: item)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 9)
                // The row artwork is phone-sized; keep it near that size.
                .readableWidth(430)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        // The banner runs up under the transparent navigation bar.
        .ignoresSafeArea(edges: .top)
        .background(Color(white: 0.97).ignoresSafeArea())
        .environment(\.colorScheme, .light)
    }
}

/// One row: the row's artwork, which already carries its title (and the
/// play mark on "How does it work?"); the UIKit cell drew the same title on
/// top of it. VoiceOver reads the title.
private struct NewPolicyRow: View {

    let item: NewPolicyItem

    var body: some View {
        Image(item.imageName)
            .resizable()
            .scaledToFit()
            .clipShape(.rect(cornerRadius: 10))
            .contentShape(.rect)
            .accessibilityLabel(item.title)
    }
}

extension Color {
    /// Dark gray of the policy screen titles.
    static let policyTitle = Color(red: 0.278, green: 0.298, blue: 0.325)
    /// Blue of the policy screen subtitles.
    static let policySubtitle = Color(red: 0.290, green: 0.506, blue: 0.714)
}

#if DEBUG
#Preview("Create New Environmental Policy") {
    NewPolicyView()
}
#endif
