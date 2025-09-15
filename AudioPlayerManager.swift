//
//  AudioPlayerManager.swift
//  Zenlife
//
//  Created by SAIL on 03/07/25.
//

import AVFoundation
import Combine

class AudioPlayerManager: ObservableObject {
    static let shared = AudioPlayerManager()
    
    private var player: AVAudioPlayer?
    
    @Published var isPlaying: Bool = false
    @Published var progress: Double = 0.0
    @Published var duration: Double = 1.0
    @Published var volume: Float = 1.0 { // Volume ranges from 0.0 to 1.0
        didSet {
            player?.volume = volume
        }
    }

    private var timer: Timer?

    private init() {}

    func play(trackName: String) {
        guard let url = Bundle.main.url(forResource: trackName, withExtension: "mp3") else {
            print("Audio file \(trackName) not found")
            return
        }

        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
            player?.volume = volume  // Set initial volume
            duration = player?.duration ?? 1.0
            player?.play()
            isPlaying = true
            startTimer()
        } catch {
            print("Failed to play audio: \(error.localizedDescription)")
        }
    }

    func pause() {
        player?.pause()
        isPlaying = false
        stopTimer()
    }

    func resume() {
        player?.play()
        isPlaying = true
        startTimer()
    }

    func seek(to value: Double) {
        player?.currentTime = value
        progress = value
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            guard let player = self.player else { return }
            self.progress = player.currentTime
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
