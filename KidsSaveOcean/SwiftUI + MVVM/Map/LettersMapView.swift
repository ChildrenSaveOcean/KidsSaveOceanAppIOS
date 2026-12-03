//
//  LettersMapView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import MapKit
import SwiftUI

/// The world map with one blue pin per country that received letters,
/// showing the count. Wraps `MKMapView` to keep the existing pins and
/// callouts (`KSOCustomMapPin`), which SwiftUI's `Map` can't show on iOS 17.
struct LettersMapView: UIViewRepresentable {

    let countries: [CountryContact]
    /// Called with the country's action when the callout's info button is tapped.
    var onOpenAction: @MainActor (Action) -> Void = { _ in }

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.register(KSOCustomMapPin.self, forAnnotationViewWithReuseIdentifier: MKMapViewDefaultAnnotationViewReuseIdentifier)
        map.delegate = context.coordinator
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {

        context.coordinator.onOpenAction = onOpenAction
        guard context.coordinator.shownCountries != countries else { return }
        context.coordinator.shownCountries = countries

        map.removeAnnotations(map.annotations)
        let pins = countries.compactMap { country in
            country.coordinates.map { KSOPinOfLetters(with: country.name, $0, country.lettersWritten, country.action) }
        }
        map.addAnnotations(pins)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onOpenAction: onOpenAction)
    }

    @MainActor
    final class Coordinator: NSObject, MKMapViewDelegate {

        var onOpenAction: @MainActor (Action) -> Void
        var shownCountries: [CountryContact]?

        init(onOpenAction: @escaping @MainActor (Action) -> Void) {
            self.onOpenAction = onOpenAction
        }

        func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
            guard let pin = view.annotation as? KSOPinOfLetters, let action = pin.action else { return }
            onOpenAction(action)
        }
    }
}
