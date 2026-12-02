//
//  SignUpUpdateView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// "Your Policy Control Center": pick a campaign location, then keep planned
/// and collected signatures up to date. Reads the stores from the environment
/// and hands them to a `SignUpModel` that owns the drafts.
struct SignUpUpdateView: View {

    /// Called for "Learn more"; the UIKit host pushes the process video.
    var onLearnMore: @MainActor () -> Void = {}
    /// Called for "Share"; the UIKit host presents the share sheet.
    var onShare: @MainActor () -> Void = {}

    @Environment(UserStore.self) private var userStore
    @Environment(CampaignStore.self) private var campaignStore
    @Environment(PolicyStore.self) private var policyStore

    var body: some View {
        SignUpUpdateScreen(
            model: SignUpModel(userStore: userStore, campaignStore: campaignStore, policyStore: policyStore),
            onLearnMore: onLearnMore,
            onShare: onShare
        )
    }
}

private struct SignUpUpdateScreen: View {

    @State private var model: SignUpModel
    let onLearnMore: @MainActor () -> Void
    let onShare: @MainActor () -> Void

    @Environment(UserStore.self) private var userStore
    @Environment(CampaignStore.self) private var campaignStore
    @Environment(PolicyStore.self) private var policyStore
    @FocusState private var focusedField: SignatureField?
    /// Height of the scroll area including what the keyboard covers; sizes
    /// the picker without screen checks.
    @State private var viewportHeight: CGFloat = 0

    init(model: SignUpModel,
         onLearnMore: @escaping @MainActor () -> Void,
         onShare: @escaping @MainActor () -> Void) {
        // @State keeps the first model for the life of the screen, so the
        // drafts survive re-renders and layout switches (e.g. folding a Duo).
        _model = State(initialValue: model)
        self.onLearnMore = onLearnMore
        self.onShare = onShare
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    HeaderImage(name: "votebg", height: 150)

                    content
                        .readableWidth()
                        .padding(.top, 10)
                        .padding(.bottom, 20)
                }
                // Like the UIKit screen, tapping outside a field closes the number
                // pad. (No keyboard toolbar: on iOS 26 it floats over the Add button.)
                .contentShape(.rect)
                .onTapGesture { focusedField = nil }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            // Height plus bottom inset stays the same while the keyboard is
            // up (the inset grows by what the height loses), so the picker
            // doesn't jump when a field gets focus.
            .onGeometryChange(for: CGFloat.self) { $0.size.height + $0.safeAreaInsets.bottom } action: {
                viewportHeight = $0
            }
            .onChange(of: focusedField) { _, field in
                // The keyboard is already in the safe area here. Show all three
                // signature rows with their buttons, not just the focused field.
                guard field != nil else { return }
                withAnimation { proxy.scrollTo(SignatureField.rowsID, anchor: .bottom) }
            }
        }
        .loadStateOverlay(LoadState.combined(policyStore.loadState, campaignStore.loadState)) {
            async let policies: Void = policyStore.load()
            async let campaigns: Void = campaignStore.load()
            _ = await (policies, campaigns)
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .onAppear { model.refresh() }
        .onChange(of: userStore.loadState) { model.refresh() }
        .onChange(of: userStore.user.locationId) { model.refresh() }
        .onChange(of: policyStore.locations) { model.refresh() }
        .onDisappear {
            // Like the UIKit screen: pick up totals other users added meanwhile.
            Task { await campaignStore.load() }
        }
        .sensoryFeedback(.success, trigger: model.savedSignaturesCount)
        .alert("Are you sure this is your location?", isPresented: isPresenting(.isThisYourLocation)) {
            Button("NO", role: .cancel) {}
            Button("YES") { model.confirmIsYourLocation() }
        }
        .alert("Are you sure you want to choose this location?", isPresented: isPresenting(.chooseThisLocation)) {
            Button("Cancel", role: .cancel) {}
            Button("OK") { model.confirmChooseLocation() }
        }
        .tint(Color(uiColor: .kidsSaveOceanBlue))
    }

    private var content: some View {
        VStack(spacing: 10) {
            header
            locationSection
            if model.hasChosenLocation {
                signatureRows
                    .padding(.horizontal, 18)
                    .padding(.top, 4)
                    .id(SignatureField.rowsID)
            }
        }
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: 10) {
            Text("Your Policy Control Center")
                .font(.custom("SFProDisplay-Semibold", size: 17, relativeTo: .headline))
                .foregroundStyle(Color(red: 0.278, green: 0.298, blue: 0.325))

            Text("Sign Up & always Update")
                .font(.custom("SFProText-Semibold", size: 14, relativeTo: .subheadline))
                .foregroundStyle(Color.secondaryText)

            // Same text as the UIKit screen, which never showed the voted policy.
            (Text("Policy chosen: ").font(.custom("SFProText-Regular", size: 15, relativeTo: .body))
             + Text("none yet - still voting").font(.custom("SFProText-Semibold", size: 15, relativeTo: .body)))
                .foregroundStyle(.black)

            Text(model.liveStateMessage)
                .font(.custom("SFProText-Semibold", size: 15, relativeTo: .body))
                .foregroundStyle(Color(red: 0.816, green: 0.008, blue: 0.106))

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 50) { headerButtons }
                VStack(spacing: 10) { headerButtons }
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20)
    }

    @ViewBuilder
    private var headerButtons: some View {
        Button("Learn more", action: onLearnMore)
            .buttonStyle(PillButtonStyle(minWidth: 95))
        Button("Share", action: onShare)
            .buttonStyle(PillButtonStyle(minWidth: 95))
    }

    // MARK: Location

    @ViewBuilder
    private var locationSection: some View {
        if model.isUserCampaignLive {
            liveCampaignSection
        } else {
            chooseLocationSection
        }
    }

    private var chooseLocationSection: some View {
        VStack(spacing: 15) {
            Picker("Location", selection: $model.selectedLocationID) {
                ForEach(model.locations, id: \.id) { location in
                    Text(location.location)
                        .foregroundStyle(.black)
                        .tag(Optional(location.id))
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(height: pickerHeight)
            .clipped()
            .border(Color(uiColor: .darkGray))
            .disabled(!model.isPickerEnabled)
            .padding(.horizontal, 10)

            Button("Choose location", action: model.chooseLocationTapped)
                .buttonStyle(PillButtonStyle(minWidth: 135))
                .disabled(!model.canChooseLocation)

            if !model.isDescribedLocationLive {
                Text("Your location is currently not live, but you can already fill out your planned signatures below.")
                    .font(.custom("SFProText-Regular", size: 15, relativeTo: .body))
                    .foregroundStyle(Color.secondaryText)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
            }
        }
    }

    private var liveCampaignSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center, spacing: 20) {
                Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 12) {
                    statRow("Signatures required:", model.userCampaign.map { String($0.signaturesRequired) } ?? "0")
                    statRow("Deadline:", "--")
                    statRow("Total collected:", model.userCampaign.map { String($0.signaturesCollected) } ?? "0")
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image("LiveCampaign")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 85)
                    .accessibilityLabel("Live campaign")
            }

            Text("Always keep your planned and collected signatures updated below")
                .font(.custom("SFProText-Regular", size: 14, relativeTo: .body))
                .foregroundStyle(Color.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 20)
    }

    private func statRow(_ title: String, _ value: String) -> some View {
        GridRow {
            Text(title)
            Text(value)
        }
        .font(.custom("SFProText-Regular", size: 14, relativeTo: .body))
        .foregroundStyle(Color.secondaryText)
    }

    /// A quarter of the visible height, between 100 and 216 points: the
    /// compact and tall sizes the UIKit screen used.
    private var pickerHeight: CGFloat {
        min(216, max(100, viewportHeight * 0.25))
    }

    // MARK: Signatures

    private var signatureRows: some View {
        VStack(spacing: 8) {
            SignatureRow(title: "Planned Signatures") {
                SignatureTextField(text: $model.plannedSignaturesText, title: "Planned Signatures")
                    .focused($focusedField, equals: .planned)
            } button: {
                Button("Update") {
                    focusedField = nil
                    model.savePlannedSignatures()
                }
                .buttonStyle(PillButtonStyle(minWidth: 80))
            }

            SignatureRow(title: "Collected Signatures") {
                SignatureTextField(text: $model.newCollectedText, title: "Collected Signatures")
                    .focused($focusedField, equals: .collected)
            } button: {
                Button("Add") {
                    focusedField = nil
                    model.addCollectedSignatures()
                }
                .buttonStyle(PillButtonStyle(minWidth: 80))
            }
            .disabled(!model.canAddCollectedSignatures)

            SignatureRow(title: "Your total collected") {
                SignatureTextField(text: .constant(String(model.userTotalCollected)), title: "Your total collected")
                    .disabled(true)
            } button: {
                // Keeps the field lined up with the ones above.
                Color.clear.frame(width: 80, height: 1)
            }
        }
    }

    private func isPresenting(_ confirmation: SignUpModel.Confirmation) -> Binding<Bool> {
        Binding {
            model.confirmation == confirmation
        } set: { isPresented in
            if !isPresented, model.confirmation == confirmation {
                model.confirmation = nil
            }
        }
    }
}

private enum SignatureField: Hashable {
    case planned
    case collected

    /// Scroll target for the block of signature rows.
    static let rowsID = "signatureRows"
}

/// Label, field and button on one line; stacked at accessibility text sizes
/// so nothing is cut off and the button stays reachable.
private struct SignatureRow<Field: View, Trailing: View>: View {

    let title: String
    @ViewBuilder var field: Field
    @ViewBuilder var button: Trailing

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) {
                label
                HStack(spacing: 10) {
                    field
                    button
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(spacing: 10) {
                label
                    .frame(maxWidth: .infinity, alignment: .leading)
                field
                    .frame(width: 91)
                button
            }
        }
    }

    private var label: some View {
        Text(title)
            .font(.custom("SFProText-Regular", size: 15, relativeTo: .body))
            .foregroundStyle(.black)
            .accessibilityHidden(true)
    }
}

/// Number field with the grey rounded border of the UIKit screen.
private struct SignatureTextField: View {

    @Binding var text: String
    let title: String

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        TextField(title, text: $text, prompt: Text(verbatim: ""))
            .keyboardType(.numberPad)
            .font(.custom("SFProText-Regular", size: 14, relativeTo: .body))
            .foregroundStyle(.black)
            .padding(.horizontal, 8)
            .frame(minHeight: 34)
            .background(Color.white, in: .rect(cornerRadius: 10))
            .overlay {
                RoundedRectangle(cornerRadius: 10).strokeBorder(Color.gray, lineWidth: 1)
            }
            .opacity(isEnabled ? 1 : 0.5)
    }
}

/// Blue rounded button used across the screen; faded when disabled.
private struct PillButtonStyle: ButtonStyle {

    var minWidth: CGFloat

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        configuration.label
            .font(.custom("SFProDisplay-Semibold", size: 15, relativeTo: .body))
            .foregroundStyle(.white)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .frame(minWidth: minWidth, minHeight: 30)
            .fixedSize()
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .background(Color("KidSaveOcean Blue"), in: .rect(cornerRadius: 15))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.5)
    }
}

private extension Color {
    /// Grey body text of the UIKit screen.
    static let secondaryText = Color(red: 0.325, green: 0.345, blue: 0.373)
}

#if DEBUG

#Preview("Not signed up") {
    NavigationStack {
        SignUpUpdateView()
    }
    .appEnvironment(.preview(seed: SignUpPreviewData.seed()))
}

#Preview("Live campaign") {
    NavigationStack {
        SignUpUpdateView()
    }
    .appEnvironment(.preview(seed: SignUpPreviewData.seed(user: [
        "location_id": "loc_ca",
        "signatures_pledged": 40,
        "campaign": ["campaign_id": "camp_ca", "signatures_collected": 12]
    ])))
}

#Preview("Loading") {
    SignUpUpdateView()
        .appEnvironment(.preview(load: false))
}

/// Locations and campaigns for the Sign Up previews.
private enum SignUpPreviewData {

    static func seed(user overrides: [String: Any] = [:]) -> [String: Any] {
        PreviewData.firebase.merging([
            "\(FirebasePath.users)/\(PreviewData.uid)": PreviewData.user.merging(overrides) { _, new in new },
            FirebasePath.hijackPolicyLocations: [
                "loc_ca": ["location": "California"],
                "loc_wa": ["location": "Washington"],
                "loc_or": ["location": "Oregon"]
            ],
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

#endif
