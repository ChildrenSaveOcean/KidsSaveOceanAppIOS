//
//  DashboardModel.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import CoreGraphics
import Foundation
import Observation

/// Screen model for the Activist Dashboard: which of the six tasks the knob
/// points at (and where it came from, for the animations), completing a task,
/// and where "How?" leads. Survives layout switches such as folding a Duo.
@Observable
@MainActor
final class DashboardModel {

    /// The six tasks on the dashboard, in knob order.
    nonisolated static let tasks: [DashboardTask] = [
        .research, .write_letter_about_plastic, .write_letter_about_climate,
        .share, .local_politics, .protest
    ]

    /// Where "How?" takes the user for each task.
    enum HowTo: Equatable {
        case studentResources
        case writeToWhere
        case share
        case policyToolkit
        case activist
    }

    private(set) var selectedIndex = 0
    /// Index the knob moved from; sets the animation length like before.
    private(set) var previousIndex = 0

    @ObservationIgnored private let userStore: UserStore
    @ObservationIgnored private let playClick: @MainActor (Int) -> Void

    /// - Parameter playClick: plays the knob click for a task index.
    init(userStore: UserStore, playClick: @escaping @MainActor (Int) -> Void = { _ in }) {
        self.userStore = userStore
        self.playClick = playClick
    }

    var selectedTask: DashboardTask { Self.tasks[selectedIndex] }

    func isCompleted(_ index: Int) -> Bool {
        userStore.user.getTaskStatus(Self.tasks[index])
    }

    var isSelectedTaskCompleted: Bool { isCompleted(selectedIndex) }

    /// Completing needs the real user; before it loads the button does nothing.
    var canToggle: Bool { userStore.loadState.isLoaded }

    /// Number of task steps the last move covered (for animation timing).
    var stepsMoved: Int { abs(selectedIndex - previousIndex) }

    // MARK: Intents

    /// Turns the knob to a task, with a click.
    func select(_ index: Int) {
        guard Self.tasks.indices.contains(index) else { return }
        previousIndex = selectedIndex
        selectedIndex = index
        playClick(index)
    }

    func select(_ task: DashboardTask) {
        if let index = Self.tasks.firstIndex(of: task) { select(index) }
    }

    /// The knob sweeps here each time the Dashboard appears: the first task
    /// not done yet, or the first task when all are.
    var firstIncompleteIndex: Int {
        Self.tasks.indices.first { !isCompleted($0) } ?? 0
    }

    /// "I did it!" / "Not yet".
    func toggleSelectedTask() {
        guard canToggle else { return }
        userStore.setTask(selectedTask, completed: !isSelectedTaskCompleted)
    }

    var howTo: HowTo {
        switch selectedTask {
        case .research: .studentResources
        case .write_letter_about_plastic, .write_letter_about_climate: .writeToWhere
        case .share: .share
        case .local_politics: .policyToolkit
        default: .activist
        }
    }

    // MARK: Dial geometry (pure, kept from the UIKit screen)

    /// Rotation of the Radical Meter needle for a task. The first two tasks
    /// get their own step; the third shares the second's, as before.
    nonisolated static func meterAngle(for index: Int) -> CGFloat {
        let step = CGFloat.pi / 5
        return index < 2 ? step * CGFloat(index + 1) : step * CGFloat(index)
    }

    /// Angle of the knob's dot (0 = right, clockwise on screen).
    nonisolated static func wheelAngle(for index: Int) -> CGFloat {
        CGFloat.pi / 2 + 2 * CGFloat.pi / 7 * CGFloat(index + 1)
    }

    /// The task whose tick on the knob is closest to `angle`, for taps on
    /// the knob.
    nonisolated static func task(nearestWheelAngle angle: CGFloat) -> Int {
        func distance(_ index: Int) -> CGFloat {
            let delta = abs(atan2(sin(angle - wheelAngle(for: index)), cos(angle - wheelAngle(for: index))))
            return delta
        }
        return tasks.indices.min { distance($0) < distance($1) } ?? 0
    }
}
