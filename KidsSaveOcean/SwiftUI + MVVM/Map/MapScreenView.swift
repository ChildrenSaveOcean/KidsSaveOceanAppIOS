//
//  MapScreenView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// What the Map tab shows below its header on a compact-width screen.
enum MapSegment: Hashable {
    case map
    case top10
}

/// State the Map tab root shares with `MapScreenView`: the segment a deep
/// link asked for.
@Observable
@MainActor
final class MapScreenState {

    var segment: MapSegment = .map
}

/// The Map tab: totals, "Enter your letter", and the countries that received
/// letters, as pins on a map and as a top 10. In compact width a segmented
/// control switches between map and list like before; in regular width (the
/// inner display of iPhone Duo) both are shown side by side.
struct MapScreenView: View {

    let state: MapScreenState
    var onEnterLetter: @MainActor () -> Void = {}
    var onOpenAction: @MainActor (Action) -> Void = { _ in }
    /// Called after the top entry has blinked for a new high score.
    var onHighScoreSeen: @MainActor () -> Void = {}

    @Environment(CountriesStore.self) private var countriesStore
    @Environment(NotificationStore.self) private var notifications
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var isBlinkingTopRow = false

    private var isRegularWidth: Bool { horizontalSizeClass == .regular }

    private var showsList: Bool { isRegularWidth || state.segment == .top10 }

    /// Compact width with "Top 10 View" selected.
    private var isListCoveringMap: Bool { !isRegularWidth && state.segment == .top10 }

    private var leaderboard: [CountryContact] { countriesStore.leaderboard }

    var body: some View {
        VStack(spacing: 0) {
            MapHeader(
                totals: LetterTotals.current(in: countriesStore),
                segment: Binding { state.segment } set: { state.segment = $0 },
                showsSegmentPicker: !isRegularWidth,
                onEnterLetter: onEnterLetter
            )

            content
                .loadStateOverlay(countriesStore.loadState) {
                    await countriesStore.load()
                }
        }
        .background(Color(white: 0.97).ignoresSafeArea())
        .environment(\.colorScheme, .light)
        // Like the UIKit screen's reloadMap(): keep the saved totals current
        // after every change (new letters, refreshes), not just the first load.
        .onChange(of: countriesStore.loadState, initial: true) { saveTotalsIfLoaded() }
        .onChange(of: LetterTotals.current(in: countriesStore)) { saveTotalsIfLoaded() }
        .onChange(of: showsList, initial: true) { blinkTopRowIfNeeded() }
        .onChange(of: notifications.isActive(.newHighScore)) { blinkTopRowIfNeeded() }
        .onChange(of: leaderboard) { blinkTopRowIfNeeded() }
    }

    /// The map always sits at the same place in the view tree, so switching
    /// to the top 10 or between size classes (folding a Duo) keeps the same
    /// `MKMapView` and the position the user panned to. In compact width the
    /// list covers the map instead of replacing it, as the UIKit screen hid it.
    private var content: some View {
        HStack(spacing: 0) {
            LettersMapView(countries: leaderboard, onOpenAction: onOpenAction)
                // Down to the screen's bottom edge, under the tab bar; the
                // map keeps its legal label inside the safe area itself.
                .ignoresSafeArea(edges: [.horizontal, .bottom])
                .accessibilityHidden(isListCoveringMap)
                .overlay {
                    if isListCoveringMap {
                        TopTenList(countries: leaderboard, isBlinkingTopRow: isBlinkingTopRow)
                            .background(Color(white: 0.97))
                    }
                }

            if isRegularWidth {
                Divider()
                TopTenList(countries: leaderboard, isBlinkingTopRow: isBlinkingTopRow)
                    .frame(width: 360)
            }
        }
    }

    private func saveTotalsIfLoaded() {
        guard countriesStore.loadState.isLoaded else { return }
        LetterTotals.current(in: countriesStore).save()
    }

    /// Flashes the first place a few times when a new-high-score notification
    /// is pending and the list is on screen, then marks it seen.
    private func blinkTopRowIfNeeded() {

        guard showsList, notifications.isActive(.newHighScore), !leaderboard.isEmpty, !isBlinkingTopRow else { return }
        withAnimation(.easeInOut(duration: 0.2).repeatCount(9, autoreverses: true)) {
            isBlinkingTopRow = true
        } completion: {
            isBlinkingTopRow = false
            onHighScoreSeen()
        }
    }
}

/// Background artwork with the segment picker, the two totals and the
/// "Enter your letter" button.
private struct MapHeader: View {

    let totals: LetterTotals
    @Binding var segment: MapSegment
    let showsSegmentPicker: Bool
    let onEnterLetter: @MainActor () -> Void

    var body: some View {
        VStack(spacing: 24) {
            if showsSegmentPicker {
                MapSegmentControl(selection: $segment)
            }

            HStack(alignment: .top) {
                total(totals.letters, label: "Letters Written")
                total(totals.countries, label: "Countries")
            }
            .padding(.horizontal, 40)

            Button(action: onEnterLetter) {
                Text("Enter your letter")
                    .font(.body)
                    .foregroundStyle(.white)
                    .frame(maxWidth: 290, minHeight: 41)
                    .background(Color("KidSaveOcean Blue"), in: .rect(cornerRadius: 5))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 40)
        }
        .padding(.top, 8)
        .padding(.bottom, 20)
        .readableWidth()
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .background {
            // The artwork fills the header and runs up under the status bar;
            // the overlay keeps its aspect-filled size from affecting layout.
            Color.clear
                .overlay {
                    Image("mapViewB-1")
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
                .ignoresSafeArea(edges: [.top, .horizontal])
                .accessibilityHidden(true)
        }
    }

    private func total(_ value: Int, label: String) -> some View {
        VStack(spacing: 12) {
            Text(value, format: .number)
                .font(.system(size: 38))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
            Text(label)
                .font(.body)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Blue outlined two-segment switch, styled like the UIKit screen's
/// `UISegmentedControl` (blue selected segment, blue text otherwise).
private struct MapSegmentControl: View {

    @Binding var selection: MapSegment

    var body: some View {
        HStack(spacing: 0) {
            segment("Map", .map)
            segment("Top 10 View", .top10)
        }
        .padding(2)
        .overlay(Capsule().strokeBorder(Color("KidSaveOcean Blue"), lineWidth: 1))
        .fixedSize()
        .accessibilityElement(children: .contain)
    }

    private func segment(_ title: String, _ value: MapSegment) -> some View {
        let isSelected = selection == value
        return Button { selection = value } label: {
            Text(title)
                .font(.subheadline)
                .lineLimit(1)
                .foregroundStyle(isSelected ? Color.white : Color("KidSaveOcean Blue"))
                .padding(.horizontal, 18)
                .frame(minWidth: 112, minHeight: 28)
                .background(isSelected ? Color("KidSaveOcean Blue") : Color.clear, in: .capsule)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// The ten countries with the most letters.
private struct TopTenList: View {

    let countries: [CountryContact]
    let isBlinkingTopRow: Bool

    /// One random dot colour per place, kept for the life of the list like
    /// the UIKit cells did.
    @State private var dotColors: [Color] = (0..<10).map { _ in Color.random() }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(countries.prefix(10).enumerated()), id: \.element.code) { index, country in
                    row(place: index + 1, country: country)
                        .overlay {
                            if index == 0 {
                                Color("KidSaveOcean Blue")
                                    .opacity(isBlinkingTopRow ? 0.6 : 0)
                                    .allowsHitTesting(false)
                            }
                        }
                    Divider().padding(.leading, 20)
                }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private func row(place: Int, country: CountryContact) -> some View {
        HStack(spacing: 5) {
            Text(place, format: .number)
                .font(.system(size: 13))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(dotColors[place - 1], in: .circle)
            Text(country.name)
                .foregroundStyle(.black)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(country.lettersWritten, format: .number)
                .foregroundStyle(Color(white: 0.667))
        }
        .font(.body)
        .padding(.horizontal, 10)
        .frame(minHeight: 62)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG

#Preview("Map") {
    MapScreenView(state: MapScreenState())
        .appEnvironment(.preview(seed: MapPreviewData.seed))
}

#Preview("Top 10, new high score") {
    let state = MapScreenState()
    state.segment = .top10
    return MapScreenView(state: state)
        .appEnvironment(.preview(seed: MapPreviewData.seed, notifications: [.newHighScore]))
}

/// A few countries with letters for the Map previews.
private enum MapPreviewData {

    static var seed: [String: Any] {
        PreviewData.firebase.merging([
            FirebasePath.countries: [
                "AE": country("United Arab Emirates", lat: 24.45, lon: 54.38, letters: 13),
                "AT": country("Austria", lat: 48.21, lon: 16.37, letters: 3),
                "US": country("United States", lat: 38.9, lon: -77.04, letters: 3),
                "MX": country("Mexico", lat: 19.43, lon: -99.13, letters: 2),
                "FR": country("France", lat: 48.86, lon: 2.35, letters: 0)
            ]
        ]) { _, new in new }
    }

    static func country(_ name: String, lat: Double, lon: Double, letters: Int) -> [String: Any] {
        ["country_name": name, "country_address": "", "latitude": lat, "longitude": lon,
         "letters_written_to_country": letters]
    }
}

#endif
