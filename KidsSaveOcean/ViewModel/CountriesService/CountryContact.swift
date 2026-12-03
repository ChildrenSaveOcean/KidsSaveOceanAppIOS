//
//  CountryContact.swift
//  KidsSaveOcean
//
//  Created by Oleg Ivaniv on 8/9/18.
//  Copyright © 2018 KidsSaveOcean. All rights reserved.
//

import CoreLocation

struct CountryContact: Codable, Sendable, Equatable, FirebaseKeyed {

    enum CodingKeys: String, CodingKey {
        case name = "country_name"
        case address = "country_address"
        case longitude, latitude
        case number = "country_number"
        case headOfState = "country_head_of_state_title"
        case lettersWritten = "letters_written_to_country"
    }

    /// Firebase child key (ISO country code); not part of the payload.
    var code: String = ""

    let name: String
    let address: String?

    private var longitude: Double = 0
    private var latitude: Double = 0

    var number: Int?
    var lettersWritten: Int = 0
    var headOfState: String?

    /// Merged in from the ACTIONS node; not part of the country payload.
    var action: Action?

    var coordinates: CLLocationCoordinate2D? {

        get {
            CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }

        set {
            if let coordinates = newValue {
                latitude = coordinates.latitude
                longitude = coordinates.longitude
            }
        }
    }

    init(code: String, name: String, address: String?, coordinates: CLLocationCoordinate2D?) {
        self.code = code
        self.name = name
        self.address = address
        self.coordinates = coordinates
    }

    func keyed(_ key: String) -> CountryContact {
        var copy = self
        copy.code = key
        return copy
    }
}
