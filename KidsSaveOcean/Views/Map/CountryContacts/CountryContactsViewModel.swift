//
//  CountryContactsViewModel.swift
//  KidsSaveOcean
//
//  Created by Oleg Ivaniv on 8/6/18.
//  Copyright © 2018 KidsSaveOcean. All rights reserved.
//

import UIKit
import MapKit

@MainActor
final class CountryContactsViewModel: NSObject {

    private(set) var countriesContacts = [CountryContact]()
    var allCountries: [CountryContact]?

    func fetchCountries() {
        if let allCountries = allCountries, allCountries.count > 0 {
            return
        }

        var countries = [CountryContact]()
        for code in Locale.isoRegionCodes as [String] {
            if let name = Locale.autoupdatingCurrent.localizedString(forRegionCode: code) {
                countries.append(CountryContact(code: code, name: name, address: nil, coordinates: nil))
            }
        }

        allCountries = countries.sorted(by: { (country1, country2) -> Bool in
            country1.name < country2.name
        })
    }

    func fetchContacts(from store: CountriesStore? = nil, _ completion: (() -> Void)?) {

        let store = store ?? AppEnvironment.current.countriesStore

        if !store.countries.isEmpty {
            countriesContacts = store.countries
            completion?()

            return
        }

        Task {
            await store.load()
            countriesContacts = store.countries
            completion?()
        }
    }

    func contact(of countryCode: String) -> CountryContact? {
        return countriesContacts.filter {
            $0.code == countryCode
            }.first
    }
}
