//
//  UserStore.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/01/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import Foundation
import Observation
import os

/// Single source of truth for the signed-in user. Replaces `User.shared`,
/// `User.fetchUserFBData()` and the `.userDataHasBeenLoaded` broadcast.
///
/// Intents mutate `user` synchronously (so UIKit can redraw right away) and
/// queue a save. Saves run one after another, so an older snapshot can never
/// land after a newer one. Await the returned task (or `flush()`) when the
/// write itself matters, e.g. in tests or before the app is suspended.
@Observable
@MainActor
final class UserStore {

    private(set) var user = User()
    private(set) var loadState: LoadState = .idle
    /// Last failed save, if any. Saving never crashes the app.
    private(set) var lastSaveError: String?

    @ObservationIgnored private let repository: UserRepository
    @ObservationIgnored private let client: FirebaseClientProtocol
    @ObservationIgnored private let persistLocally: @MainActor (User) -> Void
    @ObservationIgnored private var pendingSave: Task<Void, Never>?
    @ObservationIgnored private let logger = Logger(subsystem: "KidsSaveOcean", category: "UserStore")

    init(
        client: FirebaseClientProtocol,
        persistLocally: @escaping @MainActor (User) -> Void = { UserStore.mirrorToUserDefaults($0) }
    ) {
        self.client = client
        self.repository = UserRepository(client: client)
        self.persistLocally = persistLocally
    }

    // MARK: Loading

    /// Signs in anonymously if needed and fetches the user. A missing node
    /// (first launch) is not an error: the store keeps its current `User`
    /// (which may already hold onboarding choices) and creates the node.
    func load() async {

        guard loadState != .loading else { return }
        loadState = .loading

        do {
            let uid = try await client.ensureAnonymousAuth()
            let fetched = try await repository.fetch(uid: uid)
            if let fetched {
                user = fetched
            }
            loadState = .loaded
            if fetched == nil {
                await scheduleSave().value
            }
        } catch {
            logger.error("Loading user failed: \(String(describing: error), privacy: .public)")
            loadState = .failed(String(describing: error))
        }
    }

    // MARK: Intents

    @discardableResult
    func setTask(_ task: DashboardTask, completed: Bool) -> Task<Void, Never> {
        user.setTaskStatus(task: task, value: completed)
        return scheduleSave()
    }

    @discardableResult
    func incrementLettersWritten() -> Task<Void, Never> {
        user.lettersWritten += 1
        return scheduleSave()
    }

    @discardableResult
    func setUserType(_ userType: UserType) -> Task<Void, Never> {
        user.userType = userType
        return scheduleSave()
    }

    @discardableResult
    func selectHijackPolicy(id: String) -> Task<Void, Never> {
        user.hijackPolicySelected = id
        return scheduleSave()
    }

    @discardableResult
    func pledgeSignatures(_ count: Int) -> Task<Void, Never> {
        user.signaturesPledged = count
        return scheduleSave()
    }

    /// Joins a campaign at its location and starts the user's tally at zero.
    @discardableResult
    func joinCampaign(_ campaign: Campaign) -> Task<Void, Never> {
        user.locationId = campaign.locationId
        user.campaign = UserCampaign(id: campaign.id, signaturesCollected: 0)
        return scheduleSave()
    }

    /// Picks a location that has no campaign yet.
    @discardableResult
    func selectLocation(id: String) -> Task<Void, Never> {
        user.locationId = id
        return scheduleSave()
    }

    /// Adds signatures to the user's own campaign tally. No-op without a campaign.
    @discardableResult
    func addCollectedSignatures(_ amount: Int) -> Task<Void, Never>? {
        guard user.campaign != nil else { return nil }
        user.campaign?.signaturesCollected += amount
        return scheduleSave()
    }

    // MARK: Persistence

    /// Waits for every queued save to finish.
    func flush() async {
        await pendingSave?.value
    }

    private func scheduleSave() -> Task<Void, Never> {

        let previous = pendingSave
        let task = Task { [weak self] in
            await previous?.value
            await self?.save()
        }
        pendingSave = task
        return task
    }

    /// Persists the current user. Skips the remote write until the first load
    /// finished, so an empty `User()` never overwrites real data.
    private func save() async {

        persistLocally(user)
        guard loadState.isLoaded else { return }

        do {
            let uid = try await client.ensureAnonymousAuth()
            try await repository.save(user, uid: uid)
            lastSaveError = nil
        } catch {
            logger.error("Saving user failed: \(String(describing: error), privacy: .public)")
            lastSaveError = String(describing: error)
        }
    }

    static func mirrorToUserDefaults(_ user: User) {
        UserDefaultsHelper.saveCompletionTasksStatus(DashboardTask.allCases.map { user.getTaskStatus($0) })
        UserDefaultsHelper.saveLetterNumber(user.lettersWritten)
    }
}
