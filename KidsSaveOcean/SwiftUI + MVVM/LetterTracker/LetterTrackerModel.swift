//
//  LetterTrackerModel.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import CoreLocation
import Foundation
import Observation

/// Screen model for the Letter Tracker: the country picked in the wheel, the
/// two confirmation steps, and recording the letter in both the country tally
/// and the user's own count.
@Observable
@MainActor
final class LetterTrackerModel {

    enum Step: Equatable {
        /// "Are you certain you've stamped and mailed it?"
        case confirmMailed
        /// "Your Letter Has Been Recorded"
        case recorded
    }

    /// Country code highlighted in the wheel.
    var selectedCode: String?
    /// Alert currently shown, if any.
    var step: Step?

    @ObservationIgnored private let countriesStore: CountriesStore
    @ObservationIgnored private let userStore: UserStore

    init(countriesStore: CountriesStore, userStore: UserStore) {
        self.countriesStore = countriesStore
        self.userStore = userStore
    }

    /// Countries a letter can be recorded for, by name.
    var countries: [CountryContact] {
        countriesStore.countries.sorted { $0.name < $1.name }
    }

    var selectedCountry: CountryContact? {
        selectedCode.flatMap(countriesStore.contact(code:))
    }

    var canSubmit: Bool { selectedCountry != nil }

    /// Starts on the country nearest to the user (or the device region) once
    /// countries are loaded; falls back to the first one. Leaves a choice the
    /// user already made alone.
    func preselect(near location: CLLocation?, regionCode: String? = Locale.current.region?.identifier) {

        guard selectedCountry == nil else { return }
        selectedCode = countriesStore.userCountry(near: location, regionCode: regionCode)?.code ?? countries.first?.code
    }

    /// "Submit".
    func submitTapped() {
        guard canSubmit else { return }
        step = .confirmMailed
    }

    /// "Yes, I've already mailed it!": adds the letter to the country's
    /// tally. Returns the save, for callers that need to await it.
    @discardableResult
    func confirmMailed() -> Task<Void, Never>? {

        guard let code = selectedCountry?.code else {
            step = nil
            return nil
        }
        step = .recorded
        return Task { await countriesStore.recordLetter(forCountry: code) }
    }

    /// "Fatechangers click here": counts the letter for the user. The host
    /// then opens the Dashboard.
    func finish() {
        step = nil
        userStore.incrementLettersWritten()
    }
}
