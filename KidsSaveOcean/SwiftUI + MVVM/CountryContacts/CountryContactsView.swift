//
//  CountryContactsView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// Every region the device knows, by localized name: the country list of the
/// "Who do I write a letter to?" picker. Replaces
/// `CountryContactsViewModel.fetchCountries()`.
enum RegionList {

    struct Region: Hashable, Identifiable, Sendable {
        let code: String
        let name: String
        var id: String { code }
    }

    static func all(locale: Locale = .autoupdatingCurrent) -> [Region] {
        Locale.Region.isoRegions
            .filter(isCountryOrTerritory)
            .map(\.identifier)
            .compactMap { code in locale.localizedString(forRegionCode: code).map { Region(code: code, name: $0) } }
            .sorted { $0.name < $1.name }
    }

    /// The same set as the deprecated `Locale.isoRegionCodes` the UIKit
    /// screen used: two-letter codes inside a continent, so groupings such as
    /// the United Nations (UN), EU, Eurozone and Outlying Oceania (QO) and
    /// numeric areas such as "World" are left out.
    private static func isCountryOrTerritory(_ region: Locale.Region) -> Bool {
        let code = region.identifier
        return code.count == 2
            && code.allSatisfy(\.isLetter)
            && code != "QO"
            && region.containingRegion != nil
    }
}

/// "Who do I write a letter to?": pick a country to see where to send a
/// letter. MV: reads `CountriesStore` and `LocationStore` from the
/// environment. In compact width "Submit" opens the address on its own screen
/// like before; in regular width (iPhone Duo inner display) the address is
/// shown next to the picker and follows the selection.
struct CountryContactsView: View {

    /// Called with the chosen country's contact (nil when there is none);
    /// the router pushes the details screen.
    var onSubmit: @MainActor (CountryContact?) -> Void = { _ in }

    @Environment(CountriesStore.self) private var countriesStore
    @Environment(LocationStore.self) private var locationStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    // Above the layout branch, so folding a Duo keeps the selection.
    @State private var regions = RegionList.all()
    @State private var selectedCode: String?
    @State private var hasUserPicked = false
    @State private var isLoadingContacts = false

    private var isRegularWidth: Bool { horizontalSizeClass == .regular }

    private var selectedContact: CountryContact? {
        selectedCode.flatMap(countriesStore.contact(code:))
    }

    var body: some View {
        Group {
            if isRegularWidth {
                // One full-width banner (under the white navigation title),
                // then the picker and the address side by side.
                VStack(spacing: 0) {
                    HeaderImage(name: "CountryContactsWhales", height: 220)
                    HStack(alignment: .top, spacing: 0) {
                        chooser(showsHeader: false, showsSubmit: false)
                            .frame(maxWidth: 480)
                        Divider()
                        ContactDetailsView(contact: selectedContact, showsHeader: false)
                            .loadStateOverlay(countriesStore.loadState) {
                                await countriesStore.load()
                            }
                    }
                }
                .ignoresSafeArea(edges: .top)
            } else {
                chooser(showsHeader: true, showsSubmit: true)
            }
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .onAppear(perform: preselectUserCountry)
        .onChange(of: countriesStore.countries) { preselectUserCountry() }
    }

    private func chooser(showsHeader: Bool, showsSubmit: Bool) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                if showsHeader {
                    HeaderImage(name: "CountryContactsWhales", height: 220)
                }

                VStack(spacing: 12) {
                    Text("Who do I write a letter to?")
                        .font(.custom("SFProDisplay-Semibold", size: 22, relativeTo: .title2))
                        .foregroundStyle(Color(red: 0.278, green: 0.298, blue: 0.325))
                    Text("To tell my government how I feel")
                        .font(.custom("SFProText-Semibold", size: 13, relativeTo: .footnote))
                        .foregroundStyle(Color(red: 0.047, green: 0.373, blue: 0.871))
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.top, 10)

                Text("Select Your Country")
                    .font(.custom("SFProText-Semibold", size: 17, relativeTo: .headline))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.top, 20)

                Picker("Country", selection: Binding {
                    selectedCode
                } set: {
                    selectedCode = $0
                    hasUserPicked = true
                }) {
                    ForEach(regions) { region in
                        Text(region.name)
                            .foregroundStyle(.black)
                            .tag(Optional(region.code))
                    }
                }
                .pickerStyle(.wheel)
                .labelsHidden()
                .padding(.horizontal, 8)
            }
            .readableWidth()
        }
        .scrollBounceBehavior(.basedOnSize)
        // The whales run up under the transparent navigation bar and its
        // white title, like the UIKit screen, with no frosted band over them.
        .hidesTopScrollEdgeEffect()
        .ignoresSafeArea(edges: showsHeader ? .top : [])
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if showsSubmit {
                submitButton
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
            }
        }
    }

    private var submitButton: some View {
        Button(action: submit) {
            ZStack {
                Text("Submit").opacity(isLoadingContacts ? 0 : 1)
                if isLoadingContacts {
                    ProgressView().tint(.white)
                }
            }
            .font(.custom("SFProText-Semibold", size: 17, relativeTo: .headline))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .frame(minWidth: 80, minHeight: 33)
            .background(Color("KidSaveOcean Blue"), in: .rect(cornerRadius: 5))
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .buttonStyle(.plain)
        .disabled(isLoadingContacts || selectedCode == nil)
    }

    /// Opens the address, loading the contacts first if they aren't yet.
    private func submit() {

        guard !countriesStore.loadState.isLoaded else {
            onSubmit(selectedContact)
            return
        }
        isLoadingContacts = true
        Task {
            await countriesStore.load()
            isLoadingContacts = false
            onSubmit(selectedContact)
        }
    }

    /// Starts on the user's country (nearest capital, else the device
    /// region), also once contacts arrive, until the user picks one. Without
    /// a known country it starts on the first row, which is what the wheel
    /// shows. (The UIKit screen showed "no information" until the wheel moved.)
    private func preselectUserCountry() {

        guard !hasUserPicked else { return }
        let userCode = countriesStore.userCountry(near: locationStore.currentLocation)?.code
        if let userCode, regions.contains(where: { $0.code == userCode }) {
            selectedCode = userCode
        } else if selectedCode == nil {
            selectedCode = regions.first?.code
        }
    }
}

#if DEBUG

#Preview("Phone") {
    NavigationStack {
        CountryContactsView()
    }
    .appEnvironment(.preview(seed: CountryContactsPreviewData.seed))
}

/// A couple of country contacts for the previews.
enum CountryContactsPreviewData {

    static var seed: [String: Any] {
        PreviewData.firebase.merging([
            FirebasePath.countries: [
                "US": ["country_name": "United States", "latitude": 38.9, "longitude": -77.04,
                       "country_address": "The White House\n1600 Pennsylvania Avenue NW\nWASHINGTON, DC 20500",
                       "letters_written_to_country": 3],
                "AT": ["country_name": "Austria", "latitude": 48.21, "longitude": 16.37,
                       "country_address": "Bundeskanzleramt\nBallhausplatz 2\n1010 Wien",
                       "letters_written_to_country": 3]
            ]
        ]) { _, new in new }
    }
}

#endif
