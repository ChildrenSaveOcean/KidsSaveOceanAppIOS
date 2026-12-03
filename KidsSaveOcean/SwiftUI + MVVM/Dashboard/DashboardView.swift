//
//  DashboardView.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import SwiftUI

/// What the Dashboard asks its tab root to do.
struct DashboardActions {
    var howTo: @MainActor (DashboardModel.HowTo) -> Void = { _ in }
    var openActionAlert: @MainActor () -> Void = {}
    var openHelpVideo: @MainActor () -> Void = {}
}

/// The Activist Dashboard: six task icons, the Radical Meter with the
/// selected task, and the knob and Action Alert below. The artwork keeps its
/// iPhone proportions; on wide displays it is centred at a phone-like width.
/// Replaces `DashboardViewController`.
struct DashboardView: View {

    let model: DashboardModel
    var actions = DashboardActions()

    @Environment(UserStore.self) private var userStore
    @Environment(NotificationStore.self) private var notifications

    @State private var isShowingActionAlertInfo = false
    @State private var iconsFrame: CGRect = .zero
    @State private var boardFrame: CGRect = .zero
    @State private var wheelFrame: CGRect = .zero
    @State private var viewportHeight: CGFloat = 0
    @State private var topSafeArea: CGFloat = 0

    /// Space above the task icons when nothing (status bar, Dynamic Island)
    /// takes the top of the screen, like the iPhone Duo's side status bar.
    private static let minimumTopSpace: CGFloat = 20

    private var isActionAlertLive: Bool { notifications.isActive(.actionAlert) }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Frames are read before padding, so the lines meet the artwork.
                topIcons
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { iconsFrame = $0 }
                    .padding(.horizontal, 26)
                    .padding(.top, max(0, Self.minimumTopSpace - topSafeArea))

                DashboardBoard(model: model, onHowTo: { actions.howTo(model.howTo) })
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { boardFrame = $0 }
                    .padding(.leading, 44)
                    .padding(.trailing, 18)
                    .padding(.top, 43)

                HStack(spacing: 10) {
                    TaskKnob(model: model)
                        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { wheelFrame = $0 }
                    actionAlertButton
                }
                .padding(.horizontal, 40)
                .padding(.top, 44)

                // Free space goes below the knob, as on the UIKit screen.
                Spacer(minLength: 56)
            }
            .frame(minHeight: viewportHeight)
            .background { DirectionLines(icons: iconsFrame, board: boardFrame, wheel: wheelFrame) }
            .coordinateSpace(.named(Self.space))
            .readableWidth(430)
        }
        .scrollBounceBehavior(.basedOnSize)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { viewportHeight = $0 }
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { topSafeArea = $0 }
        .overlay(alignment: .bottomTrailing) { helpButton }
        .background {
            // Fills the whole screen, under the tab bar too.
            Color.clear
                .overlay {
                    Image("IPHONE X background")
                        .resizable()
                        .scaledToFill()
                }
                .clipped()
                .ignoresSafeArea()
                .accessibilityHidden(true)
        }
        .overlay {
            if isShowingActionAlertInfo { actionAlertInfo }
        }
        .loadStateOverlay(userStore.loadState) {
            await userStore.load()
        }
        .environment(\.colorScheme, .light)
    }

    private nonisolated static let space = "dashboard"

    // MARK: Pieces

    private var topIcons: some View {
        HStack(spacing: 0) {
            ForEach(DashboardModel.tasks.indices, id: \.self) { index in
                if index > 0 { Spacer(minLength: 4) }
                TaskIcon(
                    isSelected: model.selectedIndex == index,
                    isCompleted: model.isCompleted(index),
                    title: DashboardModel.tasks[index].title
                ) {
                    model.select(index)
                }
            }
        }
    }

    private var actionAlertButton: some View {
        Button {
            if isActionAlertLive {
                actions.openActionAlert()
            } else {
                isShowingActionAlertInfo = true
            }
        } label: {
            Image(isActionAlertLive ? "ACTION ALERT LIVE" : "ACTION ALERT")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 156)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isActionAlertLive ? "Action Alert, new" : "Action Alert")
    }

    private var helpButton: some View {
        Button(action: actions.openHelpVideo) {
            Text(verbatim: "?")
                .font(.custom("SFProText-Semibold", size: 17))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(Color("KidSaveOcean Blue 30%"), in: .circle)
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("How the Dashboard works")
        .padding(.trailing, 14)
        .padding(.bottom, 14)
    }

    /// Shown when Action Alert has nothing new: what Action Alerts are.
    private var actionAlertInfo: some View {
        Button {
            isShowingActionAlertInfo = false
        } label: {
            ZStack {
                Color.black.opacity(0.5).ignoresSafeArea()
                HStack(spacing: 0) {
                    Text("FateChanger Action Alerts call you to support youth actions. Your unity is power.")
                        .font(.body)
                        .foregroundStyle(.black)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(width: 130, alignment: .leading)
                    Image("ACTION ALERT LIVE")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 118, height: 137)
                }
                .padding(13)
                .frame(minWidth: 270, minHeight: 163)
                .background {
                    Image("platter").resizable()
                }
                .clipShape(.rect(cornerRadius: 15))
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint("Closes")
        .transition(.opacity)
    }
}

// MARK: - Task icons

/// One of the six task icons: red until done, blue when done, with a white
/// halo while selected.
private struct TaskIcon: View {

    let isSelected: Bool
    let isCompleted: Bool
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(imageName)
                .resizable()
                .frame(width: 41, height: 41)
                .shadow(color: isSelected ? .white : .clear, radius: 15, x: 2, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(isCompleted ? "Completed" : "Incomplete")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var imageName: String {
        if isCompleted { return "dashboardIconBlue" }
        return isSelected ? "dashboardIconRed" : "dashboardIconRedNotFinished"
    }
}

// MARK: - Board

/// The white meter panel with the task strip below it.
private struct DashboardBoard: View {

    let model: DashboardModel
    let onHowTo: () -> Void

    /// "Main board" artwork, and where its top panel ends (the grey line).
    private static let artworkAspect: CGFloat = 317.0 / 263.0
    private static let topPanelShare: CGFloat = 0.665

    var body: some View {
        VStack(spacing: 0) {
            topPanel
            taskStrip
        }
    }

    /// The top of the artwork (with its "0" and fist marks), cropped at the
    /// grey line, with the meter and the status on top.
    private var topPanel: some View {
        Color.clear
            .aspectRatio(Self.artworkAspect / Self.topPanelShare, contentMode: .fit)
            .overlay(alignment: .top) {
                Image("Main board")
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .overlay {
                GeometryReader { proxy in
                    let width = proxy.size.width
                    let boardHeight = width / Self.artworkAspect
                    // Positions measured on the UIKit screen, as shares of the board.
                    RadicalMeter(index: model.selectedIndex, steps: model.stepsMoved)
                        .frame(width: width * 0.544, height: width * 0.272)
                        .position(x: width * 0.328, y: boardHeight * (0.396 - 0.272 * Self.artworkAspect / 2))

                    Image(model.isSelectedTaskCompleted ? "fist_xvmush" : "Incomplete fist and writing")
                        .resizable()
                        .scaledToFit()
                        .frame(width: width * 0.303, height: boardHeight * 0.42)
                        .position(x: width * 0.792, y: boardHeight * 0.29)
                        .accessibilityHidden(true)

                    panelLabel("Radical Meter")
                        .position(x: width * 0.33, y: boardHeight * 0.576)
                    panelLabel(model.isSelectedTaskCompleted ? "Completed!" : "Incomplete")
                        .position(x: width * 0.792, y: boardHeight * 0.576)
                }
            }
    }

    private func panelLabel(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.custom("SFProDisplay-Semibold", fixedSize: 14))
            .foregroundStyle(.black)
            .fixedSize()
    }

    /// "TASK: …" with How? and I did it! / Not yet. Grows with the text size.
    private var taskStrip: some View {
        VStack(spacing: 12) {
            (Text("TASK:  ").font(.custom("SFProDisplay-Semibold", size: 15, relativeTo: .subheadline))
             + Text(model.selectedTask.title).font(.custom("SFProDisplay-Semibold", size: 14, relativeTo: .subheadline)))
                .foregroundStyle(.black)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 80) { buttons }
                VStack(spacing: 10) { buttons }
            }
        }
        .padding(.horizontal, 19)
        .padding(.top, 14)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity)
        .background(
            Color(red: 0.81, green: 0.89, blue: 0.91),
            in: UnevenRoundedRectangle(bottomLeadingRadius: 14, bottomTrailingRadius: 14)
        )
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    @ViewBuilder
    private var buttons: some View {
        Button("How?", action: onHowTo)
            .buttonStyle(DashboardButtonStyle(fontSize: 17))
        Button(model.isSelectedTaskCompleted ? "Not yet" : "I did it!", action: model.toggleSelectedTask)
            .buttonStyle(DashboardButtonStyle(fontSize: 16))
            .disabled(!model.canToggle)
    }
}

/// Blue rounded Dashboard button.
private struct DashboardButtonStyle: ButtonStyle {

    let fontSize: CGFloat

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        configuration.label
            .font(.custom("SFProText-Semibold", size: fontSize, relativeTo: .body))
            .foregroundStyle(.white)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .frame(minWidth: 80, minHeight: 32)
            .fixedSize()
            .background(Color(red: 0.122, green: 0.631, blue: 0.914), in: .capsule)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

// MARK: - Meter

/// The Radical Meter arc with its needle; the needle swings 0.2 s per task step.
private struct RadicalMeter: View {

    let index: Int
    let steps: Int

    var body: some View {
        ZStack(alignment: .bottom) {
            Image("meterScale")
                .resizable()
            Image("Pointer")
                .resizable()
                .frame(height: 10)
                .rotationEffect(.radians(DashboardModel.meterAngle(for: index)))
                .animation(.linear(duration: 0.2 * Double(max(steps, 1))), value: index)
                .offset(y: 5)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Knob

/// The "Choose task" knob. A dot runs along an arc to the selected task's
/// tick; tapping near a tick picks that task. VoiceOver can swipe up/down.
private struct TaskKnob: View {

    let model: DashboardModel

    var body: some View {
        Image("Wheel Volume")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: 156)
            .overlay {
                GeometryReader { proxy in
                    let size = proxy.size
                    let center = CGPoint(x: size.width / 2, y: size.height / 2 - 3)
                    Image("wheelVolumePoints")
                        .resizable()
                        .frame(width: 9, height: 9)
                        .modifier(ArcPosition(
                            angle: DashboardModel.wheelAngle(for: model.selectedIndex),
                            center: center,
                            radius: size.width * 0.16
                        ))
                        .animation(.linear(duration: 0.2 * Double(max(model.stepsMoved, 1))), value: model.selectedIndex)
                    Color.clear
                        .contentShape(.rect)
                        .onTapGesture { location in
                            let angle = atan2(location.y - center.y, location.x - center.x)
                            model.select(DashboardModel.task(nearestWheelAngle: angle))
                        }
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Choose task")
            .accessibilityValue(model.selectedTask.title)
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment: model.select(min(model.selectedIndex + 1, DashboardModel.tasks.count - 1))
                case .decrement: model.select(max(model.selectedIndex - 1, 0))
                @unknown default: break
                }
            }
    }
}

/// Places a view on a circle; animating `angle` moves it along the arc
/// (the UIKit screen used a keyframe path for the same effect).
private struct ArcPosition: ViewModifier, Animatable {

    var angle: CGFloat
    let center: CGPoint
    let radius: CGFloat

    nonisolated var animatableData: CGFloat {
        get { angle }
        set { angle = newValue }
    }

    func body(content: Content) -> some View {
        content.position(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
    }
}

// MARK: - Lines

/// The white guide lines: a bracket under the task icons with a tick to
/// each one, running down the left edge to the knob. Drawn from the real
/// frames so they line up at any width (the UIKit screen used a fixed image).
private struct DirectionLines: View {

    let icons: CGRect
    let board: CGRect
    let wheel: CGRect

    var body: some View {
        Canvas { context, _ in
            guard icons != .zero, board != .zero, wheel != .zero else { return }
            let lineY = icons.maxY + 24
            let leftX = board.minX - 27
            let iconCount = CGFloat(DashboardModel.tasks.count)
            let iconStep = (icons.width - 41) / (iconCount - 1)

            var path = Path()
            path.move(to: CGPoint(x: icons.maxX - 20.5, y: lineY))
            path.addLine(to: CGPoint(x: leftX, y: lineY))
            path.addLine(to: CGPoint(x: leftX, y: wheel.minY - 30))
            path.addLine(to: CGPoint(x: wheel.minX + 6, y: wheel.minY + 4))
            for index in 0..<Int(iconCount) {
                let x = icons.minX + 20.5 + iconStep * CGFloat(index)
                path.move(to: CGPoint(x: x, y: lineY))
                path.addLine(to: CGPoint(x: x, y: lineY - 12))
            }
            context.stroke(path, with: .color(.white), style: StrokeStyle(lineWidth: 3, lineCap: .square, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}

#if DEBUG

#Preview("Dashboard") {
    let env = AppEnvironment.preview()
    let model = DashboardModel(userStore: env.userStore)
    return DashboardView(model: model)
        .appEnvironment(env)
        .onAppear { model.select(model.firstIncompleteIndex) }
}

#endif
