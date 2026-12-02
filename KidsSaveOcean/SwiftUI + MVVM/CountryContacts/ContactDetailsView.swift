//
//  ContactDetailsView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// "Write a letter to:" with the address of the chosen country's head of
/// state. Replaces `ContactDetailsViewController`.
struct ContactDetailsView: View {

    let contact: CountryContact?
    /// The banner is left out when shown next to the picker on wide screens.
    var showsHeader = true

    static let missingAddress = "Sorry, but we don't have information about this country yet."

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                if showsHeader {
                    HeaderImage(name: "CountryDetailsHeaderImage", height: 350)
                }

                VStack(alignment: .leading, spacing: 15) {
                    Text("Write a letter to:")
                        .font(.custom("SFProDisplay-Semibold", size: 24, relativeTo: .title))
                        .foregroundStyle(.black)

                    Text(contact?.address ?? Self.missingAddress)
                        .font(.custom("SFProText-Regular", size: 17, relativeTo: .body))
                        .foregroundStyle(Color(white: 0.29))
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 34)
                .padding(.top, showsHeader ? 10 : 24)
                .readableWidth()
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(edges: showsHeader ? .top : [])
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Text("Stamp, mail it off, and then enter it in the Fatechanger Map’s Tracker.")
                .font(.custom("SFProDisplay-Semibold", size: 18, relativeTo: .headline))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
    }
}

#if DEBUG

#Preview("Address") {
    ContactDetailsView(contact: CountryContact(
        code: "US", name: "United States",
        address: "The White House\n1600 Pennsylvania Avenue NW\nWASHINGTON, DC 20500",
        coordinates: nil
    ))
}

#Preview("No address") {
    ContactDetailsView(contact: nil)
}

#endif
