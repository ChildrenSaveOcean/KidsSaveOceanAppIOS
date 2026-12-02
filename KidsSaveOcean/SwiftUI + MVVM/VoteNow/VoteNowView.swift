//
//  VoteNowView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// Pick a hijack policy and vote for it. MV: reads `PolicyStore` and
/// `UserStore` from the environment and calls their intents directly.
struct VoteNowView: View {

    /// Called after a vote is cast; the UIKit host pops the screen.
    var onVoted: @MainActor () -> Void = {}

    @Environment(PolicyStore.self) private var policyStore
    @Environment(UserStore.self) private var userStore

    @State private var selectedPolicyID: String?
    @State private var isConfirmingVote = false
    @State private var isShowingAlreadyVoted = false
    @State private var hasShownAlreadyVoted = false
    /// Height of the visible scroll area; sizes the picker without screen checks.
    @State private var viewportHeight: CGFloat = 0

    private var selectedPolicy: HijackPolicy? {
        selectedPolicyID.flatMap(policyStore.policy(id:))
    }

    private var canVote: Bool {
        userStore.user.canVoteForPolicy && selectedPolicy != nil
    }

    var body: some View {
        // Scrolls when large text or a short window doesn't fit; the vote
        // button stays pinned below the content.
        ScrollView {
            VStack(spacing: 0) {
                Image("votebg")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 150)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .accessibilityHidden(true)

                content
                    .readableWidth()
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { viewportHeight = $0 }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Button("VOTE") { isConfirmingVote = true }
                .buttonStyle(VoteButtonStyle())
                .disabled(!canVote)
                .padding(.top, 8)
                .padding(.bottom, 10)
                .frame(maxWidth: .infinity)
                .background(Color.white)
        }
        .loadStateOverlay(policyStore.loadState) {
            await policyStore.load()
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .onChange(of: policyStore.loadState, initial: true) { _, state in
            guard state.isLoaded else { return }
            policiesDidLoad()
        }
        .alert("Are you sure you want to vote for this policy?", isPresented: $isConfirmingVote) {
            Button("Cancel", role: .cancel) {}
            Button("OK", action: vote)
        }
        .alert("", isPresented: $isShowingAlreadyVoted) {
            Button("Got it", role: .cancel) {}
        } message: {
            Text("Explore proposals FateChanger youth are considering for citizen ballot initiatives")
        }
        .tint(Color(uiColor: .kidsSaveOceanBlue))
    }

    private var content: some View {
        VStack(spacing: 0) {
            Text("Which environmental policy do you feel youth should try to get passed?")
                .font(.custom("SFProDisplay-Semibold", size: 19, relativeTo: .title3))
                .foregroundStyle(Color(red: 0.278, green: 0.298, blue: 0.325))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 40)
                .padding(.top, 10)

            Picker("Policy", selection: $selectedPolicyID) {
                ForEach(policyStore.sortedPolicies, id: \.id) { policy in
                    Text(policy.description)
                        .font(.custom("SFProDisplay-Semibold", size: 15, relativeTo: .body))
                        .foregroundStyle(.black)
                        .tag(Optional(policy.id))
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(height: pickerHeight)
            .clipped()

            ImpactScores(impact: selectedPolicy?.impact)
                .padding(.horizontal, 40)

            Text("Summary of Policy")
                .font(.custom("SFProText-Semibold", size: 16, relativeTo: .headline))
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 40)
                .padding(.top, 10)

            Text(selectedPolicy?.summary ?? "")
                .font(.custom("SFProText-Regular", size: 14, relativeTo: .body))
                .foregroundStyle(.black)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .padding(.horizontal, 40)
                .padding(.top, 7.5)
                .padding(.bottom, 10)
        }
    }

    /// A quarter of the visible height, between 100 and 210 points: the
    /// compact and tall sizes the UIKit screen used.
    private var pickerHeight: CGFloat {
        min(210, max(100, viewportHeight * 0.25))
    }

    private func policiesDidLoad() {

        if selectedPolicyID == nil {
            selectedPolicyID = policyStore.sortedPolicies.first?.id
        }
        if !userStore.user.hijackPolicySelected.isEmpty, !hasShownAlreadyVoted {
            hasShownAlreadyVoted = true
            isShowingAlreadyVoted = true
        }
    }

    private func vote() {

        guard let policy = selectedPolicy else { return }
        userStore.selectHijackPolicy(id: policy.id)
        Task { await policyStore.vote(forPolicy: policy.id) }
        onVoted()
    }
}

/// The three scores over the "Environmental leader feedback" artwork.
private struct ImpactScores: View {

    let impact: PolicyImpact?

    var body: some View {
        Image("Environmental_leader_feedback")
            .resizable()
            .scaledToFit()
            .frame(height: 80)
            // Overlay before widening, so the scores line up with the
            // artwork's labels at any width.
            .overlay {
                HStack(spacing: 0) {
                    score(impact?.impact)
                    score(impact?.difficulty)
                    score(impact?.impactToDifficulty)
                }
                .padding(.horizontal, 20)
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityText)
    }

    private func score(_ value: Double?) -> some View {
        Text(value.map { String($0) } ?? "")
            // Fixed size: the scores sit inside fixed-height artwork.
            .font(.custom("SFProDisplay-Semibold", fixedSize: 14))
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
    }

    private var accessibilityText: String {
        guard let impact else { return "" }
        return "Impact \(impact.impact), difficulty \(impact.difficulty), impact to difficulty \(impact.impactToDifficulty)"
    }
}

/// Round blue "VOTE" button; faded when disabled, like the UIKit version.
private struct VoteButtonStyle: ButtonStyle {

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        configuration.label
            .font(.custom("SFProDisplay-Semibold", size: 20))
            .foregroundStyle(.white)
            .lineLimit(1)
            .padding(.horizontal, 16)
            .frame(minWidth: 80, minHeight: 48)
            .fixedSize()
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .background(Color("KidSaveOcean Blue"), in: .rect(cornerRadius: 24))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.5)
    }
}

#if DEBUG

#Preview("Student") {
    NavigationStack {
        VoteNowView()
    }
    .appEnvironment(.preview())
}

#Preview("Already voted") {
    var user = PreviewData.user
    user["hijack_policy_selected"] = "hijack_policy_02"
    return NavigationStack {
        VoteNowView()
    }
    .appEnvironment(.preview(seed: PreviewData.firebase.merging(
        ["\(FirebasePath.users)/\(PreviewData.uid)": user]
    ) { _, new in new }))
}

#Preview("Loading") {
    VoteNowView()
        .appEnvironment(.preview(load: false))
}

#endif
