//
//  KnobClickPlayer.swift
//  KidsSaveOcean
//
//  Created by Maria Soboleva on 12/02/2026.
//  Copyright © 2026 KidsSaveOcean. All rights reserved.
//

import AVFoundation

/// The Dashboard knob's click. Three players take turns (by task index) so
/// quick knob moves don't cut each other off, as in the UIKit screen.
@MainActor
final class KnobClickPlayer {

    private let players: [AVAudioPlayer]

    init(bundle: Bundle = .main) {
        guard let url = bundle.url(forResource: "knobClick", withExtension: "mp3") else {
            players = []
            return
        }
        players = (0..<3).compactMap { _ in
            let player = try? AVAudioPlayer(contentsOf: url)
            player?.numberOfLoops = 1
            player?.prepareToPlay()
            return player
        }
    }

    func play(forTaskAt index: Int) {
        guard !players.isEmpty else { return }
        players[index % players.count].play()
    }
}
