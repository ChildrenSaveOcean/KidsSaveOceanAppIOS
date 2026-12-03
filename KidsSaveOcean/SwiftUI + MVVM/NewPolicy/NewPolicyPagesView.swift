//
//  NewPolicyPagesView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// "Follow these 7 Steps": the banner, the title and the numbered steps.
/// Replaces `Follow7StepsViewController`.
struct Follow7StepsView: View {

    static let steps: [LocalizedStringKey] = [
        "Watch the video about the ballot process to understand how it works.",
        "Vote on which policy you want passed.",
        "After kids decide, you’ll be notified. Check out the policy, then enter in the app how many signatures you plan to collect.",
        "Download and print the signature collection paper. Begin collecting. Share.",
        "As you collect signatures, keep them updated - see how many we need.",
        "We can’t do this alone; we must recruit other organizations to help - kids will lead, adults will follow. Tell your local newspaper,  environmental groups, your friends!",
        "You’ll be notified when and where to mail your signature papers."
    ]

    private static let textColor = Color(red: 0.325, green: 0.345, blue: 0.373)

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HeaderImage(name: "stepsbg", height: 150)

                VStack(spacing: 10) {
                    Text("Create New Environmental Policy")
                        .font(.custom("SFProDisplay-Semibold", size: 22, relativeTo: .title2))
                        .foregroundStyle(Color.policyTitle)
                    Text("7 Steps, Change the World, Repeat")
                        .font(.custom("SFProText-Regular", size: 14, relativeTo: .subheadline))
                        .foregroundStyle(Self.textColor)
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 10)
                .padding(.top, 10)

                VStack(alignment: .leading, spacing: 20) {
                    ForEach(Self.steps.indices, id: \.self) { index in
                        HStack(spacing: 20) {
                            StepNumber(number: index + 1)
                            Text(Self.steps[index])
                                .font(.custom("SFProText-Regular", size: 14, relativeTo: .subheadline))
                                .foregroundStyle(Self.textColor)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.leading, 16)
                .padding(.trailing, 10)
                .padding(.vertical, 20)
                .readableWidth()
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(edges: .top)
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
    }
}

/// The blue numbered circle of a step.
private struct StepNumber: View {

    let number: Int
    @ScaledMetric(relativeTo: .subheadline) private var size: CGFloat = 27

    var body: some View {
        Text(verbatim: "\(number)")
            .font(.custom("SFProDisplay-Semibold", size: 19.5, relativeTo: .title3))
            .foregroundStyle(.white)
            .minimumScaleFactor(0.5)
            .frame(width: size, height: size)
            .background(Color("KidSaveOcean Blue"), in: .circle)
    }
}

/// "Multiply your Impact!": white text over the blue X picture.
/// Replaces `MultiplympactViewController`.
struct MultiplyImpactView: View {

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Multiply your Impact!")
                    .font(.custom("SFProDisplay-Semibold", size: 25, relativeTo: .title))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                Text("""
                    Collecting signatures yourself is brilliant. But let’s do a little math.

                    You = Bunch of signatures

                    Now, say you get your girl scout troop or surf buddies or class to collect them too.

                    Bunch X 20-ish = Loads of signatures

                    And ask them to multiply their impact…

                    Loads X Multiplied = MONSTER IMPACT
                    """)
                    .font(.custom("SFProText-Regular", size: 16, relativeTo: .body))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 50)
            }
            .foregroundStyle(.white)
            .padding(.vertical, 20)
            .readableWidth()
        }
        .scrollBounceBehavior(.basedOnSize)
        .background { PolicyBackground(imageName: "youth_bg_blue_X") }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }
}

/// A full-screen picture behind a policy page.
struct PolicyBackground: View {

    let imageName: String

    var body: some View {
        Image(imageName)
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview("Follow these 7 Steps") {
    Follow7StepsView()
}

#Preview("Multiply your Impact") {
    MultiplyImpactView()
}
#endif
