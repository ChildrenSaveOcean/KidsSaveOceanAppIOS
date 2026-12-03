//
//  TrackTheHijackView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// What "Track the Hijack" shows for the user's live campaign. `nil` when
/// the user has no campaign or it isn't live, like the old screen choice.
struct LiveCampaignStatus: Equatable {

    let policy: String?
    let location: String
    let signaturesRequired: Int
    let signaturesCollected: Int
    let userPlanned: Int
    let userCollected: Int

    @MainActor
    init?(user: User, campaignStore: CampaignStore, policyStore: PolicyStore) {

        guard let userCampaign = user.campaign,
              let campaign = campaignStore.campaign(id: userCampaign.id), campaign.live
        else { return nil }

        policy = policyStore.policy(id: campaign.hijackPolicy)?.description
        location = policyStore.location(id: campaign.locationId)?.location ?? ""
        signaturesRequired = campaign.signaturesRequired
        signaturesCollected = campaign.signaturesCollected
        userPlanned = user.signaturesPledged
        userCollected = userCampaign.signaturesCollected
    }
}

/// "Track the Hijack": what will happen when a campaign goes live, or the
/// live campaign's numbers. Follows the stores, so it switches as soon as a
/// campaign goes live. Replaces `TrackTheHijackViewController` and
/// `TrackTheHijackLiveCampaignViewController`.
struct TrackTheHijackView: View {

    /// Set by the route: the share sheet and Sign Up & Update.
    var onSpread: @MainActor () -> Void = {}
    var onUpdate: @MainActor () -> Void = {}

    @Environment(UserStore.self) private var userStore
    @Environment(CampaignStore.self) private var campaignStore
    @Environment(PolicyStore.self) private var policyStore

    private var status: LiveCampaignStatus? {
        LiveCampaignStatus(user: userStore.user, campaignStore: campaignStore, policyStore: policyStore)
    }

    var body: some View {
        ScrollView {
            Group {
                if let status {
                    LiveCampaignContent(status: status, onSpread: onSpread, onUpdate: onUpdate)
                } else {
                    notLiveContent
                }
            }
            .foregroundStyle(.white)
            .padding(.vertical, 20)
            .readableWidth()
        }
        .scrollBounceBehavior(.basedOnSize)
        .background { PolicyBackground(imageName: "youth_bg_blue") }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    private var notLiveContent: some View {
        VStack(spacing: 20) {
            TrackTheHijackTitle()
                .padding(.horizontal, 20)
            Text("""
                When a campaign goes live, this is where you can track it: the location, deadline, how many signatures we have and need, and how many you collected.

                We’ll let you know what’s happening with notifications. But if we’re going to change the laws, we’re really going to need a lot of kids, so spread the app like a wild fire.
                """)
                .font(.custom("SFProText-Regular", size: 16, relativeTo: .body))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 50)
            Button("Spread", action: onSpread)
                .buttonStyle(PolicyButtonStyle(minWidth: 81, minHeight: 48, cornerRadius: 24))
                .padding(.top, 20)
        }
    }
}

/// "Youth-driven Environmental Policy" over "Track the Hijack".
private struct TrackTheHijackTitle: View {

    var body: some View {
        VStack(spacing: 0) {
            Text("Youth-driven Environmental Policy")
                .font(.custom("SFProDisplay-Semibold", size: 21, relativeTo: .title2))
            Text("Track the Hijack")
                .font(.custom("SFProText-Regular", size: 17, relativeTo: .body))
        }
        .multilineTextAlignment(.center)
    }
}

/// The live campaign: policy, location, signatures and the user's numbers.
private struct LiveCampaignContent: View {

    let status: LiveCampaignStatus
    let onSpread: @MainActor () -> Void
    let onUpdate: @MainActor () -> Void

    private static let detailColor = Color(red: 0.941, green: 0.961, blue: 0.988)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 24) {
                Text("LIVE!")
                    .font(.custom("SFProDisplay-Semibold", size: 34, relativeTo: .largeTitle))
                TrackTheHijackTitle()
            }
            .frame(maxWidth: .infinity)

            if let policy = status.policy {
                (Text("Policy chosen: ").font(.custom("SFProText-Regular", size: 15, relativeTo: .body))
                 + Text(policy).font(.custom("SFProText-Semibold", size: 15, relativeTo: .body)))
                    .padding(.top, 19)
            }

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 5) {
                    details
                    Spacer(minLength: 0)
                    sideButtons(axis: .vertical)
                }
                VStack(alignment: .leading, spacing: 16) {
                    details
                    sideButtons(axis: .horizontal)
                }
            }
            .padding(.top, 20)

            userSignatures
                .padding(.top, 20)
                .padding(.horizontal, -10)

            Image("LiveCampaign")
                .resizable()
                .scaledToFit()
                .frame(width: 81, height: 88)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top, 34)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 30)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Campaign location: \(status.location)")
            Text("Signatures required: \(String(status.signaturesRequired))")
            // The old screen replaced the whole label with "--": no
            // deadline is stored yet.
            Text("Deadline: --")
            Text("Total collected so far: \(String(status.signaturesCollected))")
        }
        .font(.custom("SFProText-Regular", size: 17, relativeTo: .body))
        .foregroundStyle(Self.detailColor)
    }

    @ViewBuilder
    private func sideButtons(axis: Axis) -> some View {
        let layout = axis == .vertical
            ? AnyLayout(VStackLayout(spacing: 46)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            // "More info" had no action in the UIKit screen either.
            Button("More info") {}
            Button("Spread", action: onSpread)
        }
        .buttonStyle(PolicyButtonStyle(minWidth: 81, minHeight: 33, cornerRadius: 15, fillsWidth: axis == .vertical))
        // Same width for both, like the storyboard's stack.
        .fixedSize(horizontal: axis == .vertical, vertical: false)
    }

    private var userSignatures: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 5) {
                userNumbers
                Spacer(minLength: 0)
                updateButton
            }
            VStack(alignment: .leading, spacing: 10) {
                userNumbers
                updateButton
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(red: 0.125, green: 0.761, blue: 0.871).opacity(0.907), in: .rect(cornerRadius: 10))
    }

    private var userNumbers: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Your planned signatures: \(String(status.userPlanned))")
            Text("Your collected signatures: \(String(status.userCollected))")
        }
        .font(.custom("SFProText-Regular", size: 17, relativeTo: .body))
        .foregroundStyle(Self.detailColor)
    }

    private var updateButton: some View {
        Button("Update", action: onUpdate)
            .buttonStyle(PolicyButtonStyle(minWidth: 81, minHeight: 33, cornerRadius: 15))
    }
}

/// The blue buttons of the policy pages.
struct PolicyButtonStyle: ButtonStyle {

    let minWidth: CGFloat
    let minHeight: CGFloat
    let cornerRadius: CGFloat
    /// Takes all the width it is offered (to match a sibling's width).
    var fillsWidth = false

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        configuration.label
            .font(.custom("SFProDisplay-Semibold", size: 17, relativeTo: .headline))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .frame(minWidth: minWidth, maxWidth: fillsWidth ? .infinity : nil, minHeight: minHeight)
            .background(Color("KidSaveOcean Blue"), in: .rect(cornerRadius: cornerRadius))
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(.rect)
    }
}

#if DEBUG

/// A live campaign for previews and for checking the live page by hand.
enum TrackTheHijackPreviewData {

    static var liveSeed: [String: Any] {
        PreviewData.firebase.merging([
            "\(FirebasePath.users)/\(PreviewData.uid)": PreviewData.user.merging([
                "location_id": "loc_ca",
                "signatures_pledged": 40,
                "campaign": ["campaign_id": "camp_ca", "signatures_collected": 12]
            ]) { _, new in new },
            FirebasePath.hijackPolicyLocations: ["loc_ca": ["location": "California"]],
            FirebasePath.campaigns: [
                "camp_ca": [
                    "hijack_policy": "hijack_policy_02",
                    "signatures_collected": 230,
                    "signatures_required": 1000,
                    "location_id": "loc_ca",
                    "live": true
                ]
            ]
        ]) { _, new in new }
    }
}

#Preview("Not live") {
    TrackTheHijackView()
        .appEnvironment(.preview())
}

#Preview("Live") {
    TrackTheHijackView()
        .appEnvironment(.preview(seed: TrackTheHijackPreviewData.liveSeed))
}
#endif
