//
//  LetterTrackerView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// "Enter a Letter in the Tracker": pick the country a mailed letter went to
/// and record it. Replaces `LetterTrackerViewController`.
struct LetterTrackerView: View {

    /// Called after the letter is recorded; the UIKit host opens the Dashboard.
    var onFinished: @MainActor () -> Void = {}

    @Environment(CountriesStore.self) private var countriesStore
    @Environment(UserStore.self) private var userStore

    var body: some View {
        LetterTrackerScreen(
            model: LetterTrackerModel(countriesStore: countriesStore, userStore: userStore),
            onFinished: onFinished
        )
    }
}

private struct LetterTrackerScreen: View {

    @State private var model: LetterTrackerModel
    let onFinished: @MainActor () -> Void

    @Environment(CountriesStore.self) private var countriesStore
    @Environment(LocationStore.self) private var locationStore

    init(model: LetterTrackerModel, onFinished: @escaping @MainActor () -> Void) {
        // @State keeps the first model for the life of the screen.
        _model = State(initialValue: model)
        self.onFinished = onFinished
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Enter a Letter in the Tracker")
                    .font(.custom("SFProDisplay-Semibold", size: 23, relativeTo: .title2))
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)

                Text("Written a letter, stamped, and mailed it off? You’re awesome. You’ve got fire in your belly and stood up to change fate.")
                    .font(.custom("SFProText-Regular", size: 17, relativeTo: .body))
                    .fixedSize(horizontal: false, vertical: true)

                Text("Select the country you wrote to:")
                    .font(.custom("SFProText-Semibold", size: 17, relativeTo: .headline))
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .padding(.top, 10)

                Picker("Country", selection: $model.selectedCode) {
                    ForEach(model.countries, id: \.code) { country in
                        Text(country.name)
                            .foregroundStyle(.black)
                            .tag(Optional(country.code))
                    }
                }
                .pickerStyle(.wheel)
                .labelsHidden()
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .readableWidth()
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 12) {
                Text("Click Submit only after you’ve mailed it.")
                    .font(.custom("SFProDisplay-Semibold", size: 18, relativeTo: .headline))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Button(action: model.submitTapped) {
                    Text("Submit")
                        .font(.custom("SFProText-Semibold", size: 17, relativeTo: .headline))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .frame(minWidth: 150, minHeight: 44)
                        .background(Color("KidSaveOcean Blue"), in: .rect(cornerRadius: 5))
                }
                .buttonStyle(.plain)
                .disabled(!model.canSubmit)
                .opacity(model.canSubmit ? 1 : 0.5)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(Color.white)
        }
        .loadStateOverlay(countriesStore.loadState) {
            await countriesStore.load()
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .onAppear { model.preselect(near: locationStore.currentLocation) }
        .onChange(of: countriesStore.loadState) { model.preselect(near: locationStore.currentLocation) }
        .alert("Are you certain you've stamped and mailed it?", isPresented: isPresenting(.confirmMailed)) {
            Button("No, not yet", role: .cancel) {}
            Button("Yes, I've already mailed it!") { model.confirmMailed() }
        }
        .alert("Your Letter Has Been Recorded", isPresented: isPresenting(.recorded)) {
            Button("Fatechangers click here") {
                model.finish()
                onFinished()
            }
        } message: {
            Text("Congratulations! You're one of us now. A Fatechanger.")
        }
        .tint(Color(uiColor: .kidsSaveOceanBlue))
    }

    private func isPresenting(_ step: LetterTrackerModel.Step) -> Binding<Bool> {
        Binding {
            model.step == step
        } set: { isPresented in
            if !isPresented, model.step == step {
                model.step = nil
            }
        }
    }
}

#if DEBUG

#Preview("Letter Tracker") {
    NavigationStack {
        LetterTrackerView()
    }
    .appEnvironment(.preview(seed: CountryContactsPreviewData.seed))
}

#endif
