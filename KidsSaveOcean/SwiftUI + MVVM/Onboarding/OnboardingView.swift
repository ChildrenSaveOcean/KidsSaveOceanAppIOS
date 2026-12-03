//
//  OnboardingView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// The first-run flow: three swipeable intro pages; START opens "Who I am"
/// full screen, a card opens its intro video, and the video's forward button
/// finishes. Replaces `KSOStartPageViewController`, `Onboarding.storyboard`,
/// `UserTypeTableViewController` and `UserTypeVideoViewController`.
struct OnboardingView: View {

    @Bindable var model: OnboardingModel
    @State private var page = 0

    private static let pageCount = 3

    var body: some View {
        TabView(selection: $page) {
            IntroPage(imageName: "turtleInNet", title: "Welcome to FateChanger",
                      subtitle: "A Tool With Teeth",
                      text: "This app was designed with a single purpose: to give youth a powerful voice to protect our world’s environment. It is no ordinary app.") {
                Text("Are you ready?")
                    .font(.custom("SFProText-Regular", size: 17, relativeTo: .body))
                    .foregroundStyle(Color(red: 0.325, green: 0.345, blue: 0.373))
            }
            .tag(0)

            IntroPage(imageName: "deadBird", title: "How You Can Help",
                      subtitle: "Write, Share, Engage",
                      text: "As a student, fight to protect the ocean or stop climate change by deeply engaging your government. We’ll show you how. As a teacher, we have rich and expanding resources. As a parent or individual, you can empower the kids.") {
                EmptyView()
            }
            .tag(1)

            IntroPage(imageName: "surferOnWave", title: "Engage",
                      subtitle: "Stay connected for updates",
                      text: "Visit the app often to track our progress and get Action Alerts. Watch a growing army of determined kids change the world.") {
                Button("START", action: model.start)
                    .buttonStyle(OnboardingButtonStyle())
            }
            .tag(2)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .bottomTrailing) {
            PageDots(count: Self.pageCount, current: page)
                .padding(.trailing, 8)
                .ignoresSafeArea(edges: .bottom)
        }
        .background(Color.white.ignoresSafeArea())
        .environment(\.colorScheme, .light)
        .fullScreenCover(isPresented: $model.isChoosingUserType) {
            UserTypeFlow(model: model)
        }
    }
}

/// One intro page: the picture (half the screen), the titles, the text and
/// the page's extra (a line or a button). Scrolls at large text sizes.
private struct IntroPage<Extra: View>: View {

    let imageName: String
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let text: LocalizedStringKey
    @ViewBuilder let extra: Extra

    @State private var viewportHeight: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HeaderImage(name: imageName, height: viewportHeight > 0 ? viewportHeight / 2 + 20.5 : 320)

                VStack(spacing: 0) {
                    Text(title)
                        .font(.custom("SFProText-Semibold", size: 20, relativeTo: .title3))
                        .foregroundStyle(Color.policyTitle)
                    Text(subtitle)
                        .font(.system(.footnote))
                        .foregroundStyle(Color.policySubtitle)
                        .padding(.top, 2)
                    Text(text)
                        .font(.system(.subheadline))
                        .foregroundStyle(Color(red: 0.259, green: 0.275, blue: 0.298))
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    extra
                        .padding(.top, 70)
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.top, 15)
                .padding(.bottom, 50)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .readableWidth()
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        // The picture runs up under the status bar, like the UIKit pages.
        .ignoresSafeArea(edges: .top)
        // The whole screen's height, like the storyboard's half-height picture.
        .onGeometryChange(for: CGFloat.self) {
            $0.size.height + $0.safeAreaInsets.top + $0.safeAreaInsets.bottom
        } action: { viewportHeight = $0 }
    }
}

/// The gray page dots at the bottom right, like the UIKit page control.
private struct PageDots: View {

    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 9) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index == current ? Color(.darkGray) : Color(.lightGray))
                    .frame(width: 7, height: 7)
            }
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 8)
        .accessibilityElement()
        .accessibilityLabel("Page \(current + 1) of \(count)")
    }
}

/// "Who I am" and the intro video, shown full screen after START.
private struct UserTypeFlow: View {

    @Bindable var model: OnboardingModel

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(OnboardingModel.userTypeCards) { card in
                        Button { model.openVideo(for: card.type) } label: {
                            UserTypeCardView(card: card)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                // Phone-sized cards on wide displays.
                .readableWidth(430)
            }
            .background(Color(white: 0.96).ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $model.videoUserType) { userType in
                UserTypeVideoView(userType: userType, onBack: model.closeVideo, onGo: model.finish)
            }
        }
        .environment(\.colorScheme, .light)
    }
}

/// A "Who I am" card: the picture with its dark overlay and white texts.
private struct UserTypeCardView: View {

    let card: OnboardingModel.UserTypeCard

    var body: some View {
        Color.clear
            .aspectRatio(343.0 / 420.0, contentMode: .fit)
            .background {
                Image(card.imageName)
                    .resizable()
                    .scaledToFill()
            }
            .overlay {
                Image("overlay")
                    .resizable()
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("HOW I CAN HELP")
                        .font(.system(.caption2))
                        .foregroundStyle(Color(red: 0.773, green: 0.579, blue: 0.150))
                    Text(card.title)
                        .font(.system(.title2))
                    Text(card.description)
                        .font(.system(.subheadline))
                        .lineLimit(3)
                }
                .foregroundStyle(.white)
                .multilineTextAlignment(.leading)
                .padding(.leading, 16)
                .padding(.trailing, 10)
                .padding(.bottom, 20)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            .clipShape(.rect(cornerRadius: 15))
            .contentShape(.rect)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
    }
}

/// The intro video page with its round back and forward buttons. They are
/// shown at once (the UIKit page added them only after the page loaded, so
/// offline there was no way on).
private struct UserTypeVideoView: View {

    let userType: UserType
    let onBack: @MainActor () -> Void
    let onGo: @MainActor () -> Void

    var body: some View {
        WebIntegrationView(urlString: OnboardingModel.videoURL(for: userType), showsHistoryButtons: false)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                HStack {
                    Spacer()
                    RoundButton(systemImage: "chevron.left", label: "Back", action: onBack)
                    Spacer()
                    RoundButton(systemImage: "chevron.right", label: "Continue", action: onGo)
                    Spacer()
                }
                .padding(.vertical, 10)
                .background(Color.white)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationBarBackButtonHidden()
    }
}

private struct RoundButton: View {

    let systemImage: String
    let label: LocalizedStringKey
    let action: @MainActor () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 50, height: 50)
                .background(Color("KidSaveOcean Blue"), in: .circle)
        }
        .accessibilityLabel(label)
    }
}

/// The blue START button.
private struct OnboardingButtonStyle: ButtonStyle {

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        configuration.label
            .font(.custom("SFProDisplay-Semibold", size: 17, relativeTo: .headline))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .frame(minWidth: 186, minHeight: 51)
            .background(Color("KidSaveOcean Blue"), in: .rect(cornerRadius: 10))
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(.rect)
    }
}

#if DEBUG
#Preview("Onboarding") {
    OnboardingView(model: OnboardingModel(userStore: AppEnvironment.preview().userStore, markShown: {}, showApp: {}))
        .appEnvironment(.preview())
}
#endif
