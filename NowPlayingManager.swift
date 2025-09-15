import SwiftUI
import AVFoundation
import Combine
import MediaPlayer

class NowPlayingManager: ObservableObject {
    static let shared = NowPlayingManager()
    
    private let player = AVPlayer()
    private var timeObserver: Any?

    @Published var currentTrackTitle: String = ""
    @Published var currentTrackImage: String = ""
    @Published var currentArtist: String = "Mindful Melodies"
    @Published var currentDescription: String = ""
    @Published var isPlaying: Bool = false {
        didSet { updateNowPlayingPlaybackRate() }
    }
    @Published var currentProgress: Double = 0 {
        didSet { updateNowPlayingElapsedTime() }
    }
    @Published var trackDuration: Double = 0
    @Published var queue: [AudioTrack] = []
    @Published var currentIndex: Int = 0
    @Published var showNowPlaying: Bool = false

    var currentTrack: AudioTrack? {
        guard !queue.isEmpty, currentIndex < queue.count else { return nil }
        return queue[currentIndex]
    }

    var currentUserName: String = "kaushal"
    var currentPlaylistName: String = "nature"

    private init() {
        configureAudioSession()
        setupRemoteCommandCenter()
        UIApplication.shared.beginReceivingRemoteControlEvents()
    }

    // MARK: - Configure Audio Session
    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
            print("✅ Audio session configured for background playback")
        } catch {
            print("❌ Failed to set audio session: \(error)")
        }
    }

    // MARK: - Playback Controls
    func playTrack(title: String,
                   image: String,
                   audioPath: String,
                   artist: String = "Mindful Melodies",
                   description: String = "Stress Relief Session") {

        guard let safePath = audioPath.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let url = URL(string: "\(ServiceApi.baseURL)/uploads/sounds/\(safePath)") else {
            print("❌ Invalid URL")
            return
        }

        currentTrackTitle = title
        currentTrackImage = image
        currentArtist = artist
        currentDescription = description
        currentProgress = 0
        isPlaying = true
        showNowPlaying = true

        let item = AVPlayerItem(url: url)
        player.replaceCurrentItem(with: item)

        // ✅ Activate audio session again before playing
        do {
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("⚠️ Could not activate audio session: \(error)")
        }

        player.play()

        NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime,
                                               object: item,
                                               queue: .main) { [weak self] _ in
            self?.isPlaying = false
        }

        // Remove previous observer
        if let observer = timeObserver {
            player.removeTimeObserver(observer)
        }

        timeObserver = player.addPeriodicTimeObserver(forInterval: CMTime(seconds: 1, preferredTimescale: 1),
                                                      queue: .main) { [weak self] time in
            self?.currentProgress = time.seconds
        }

        Task { [weak self] in
            guard let self = self else { return }
            do {
                let duration = try await item.asset.load(.duration)
                await MainActor.run {
                    self.trackDuration = CMTimeGetSeconds(duration)
                }
            } catch {
                print("⚠️ Could not load duration: \(error)")
            }
        }

        updateNowPlayingInfo()
        updateCurrentSongBackend(songName: title)
    }

    func togglePlayPause() {
        if isPlaying { pause() } else { play() }
    }

    func play() {
        if !isPlaying {
            do {
                try AVAudioSession.sharedInstance().setActive(true)
            } catch {
                print("⚠️ Could not activate session: \(error)")
            }
            player.play()
            isPlaying = true
        }
    }

    func pause() {
        if isPlaying {
            player.pause()
            isPlaying = false
        }
    }

    func seek(to seconds: Double) {
        let time = CMTime(seconds: seconds, preferredTimescale: 600)
        player.seek(to: time, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            guard let self = self else { return }
            if self.isPlaying { self.player.play() }
            self.currentProgress = seconds
        }
    }

    func stopPlayback() {
        player.pause()
        isPlaying = false
        currentProgress = 0
        queue.removeAll()
        currentIndex = 0
        showNowPlaying = false
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    // MARK: - Queue Management
    func setQueue(tracks: [AudioTrack], startIndex: Int = 0, autoPlay: Bool = false) {
        guard !tracks.isEmpty else { return }
        queue = tracks
        currentIndex = startIndex
        showNowPlaying = true
        
        if autoPlay, let track = currentTrack {
            playTrack(title: track.title, image: track.image, audioPath: track.path)
        }
    }

    func playQueue(tracks: [AudioTrack], startIndex: Int = 0) {
        setQueue(tracks: tracks, startIndex: startIndex, autoPlay: true)
    }

    func skipNext() {
        guard currentIndex + 1 < queue.count else { return }
        currentIndex += 1
        if let track = currentTrack {
            playTrack(title: track.title, image: track.image, audioPath: track.path)
        }
    }

    func skipPrevious() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
        if let track = currentTrack {
            playTrack(title: track.title, image: track.image, audioPath: track.path)
        }
    }

    // MARK: - Now Playing Info
    private func updateNowPlayingInfo() {
        guard let track = currentTrack else { return }

        let artwork = MPMediaItemArtwork(boundsSize: CGSize(width: 300, height: 300)) { _ in
            if let url = URL(string: "\(ServiceApi.baseURL)/uploads/images/\(track.image)"),
               let data = try? Data(contentsOf: url),
               let image = UIImage(data: data) {
                return image
            }
            return UIImage()
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: currentArtist,
            MPMediaItemPropertyArtwork: artwork,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: currentProgress,
            MPMediaItemPropertyPlaybackDuration: trackDuration
        ]
    }

    private func updateNowPlayingElapsedTime() {
        guard var info = MPNowPlayingInfoCenter.default().nowPlayingInfo else { return }
        info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = currentProgress
        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    private func updateNowPlayingPlaybackRate() {
        MPNowPlayingInfoCenter.default().nowPlayingInfo?[MPNowPlayingInfoPropertyPlaybackRate] = isPlaying ? 1.0 : 0.0
    }

    // MARK: - Remote Command Center
    private func setupRemoteCommandCenter() {
        let commandCenter = MPRemoteCommandCenter.shared()

        commandCenter.playCommand.addTarget { [weak self] _ in
            self?.play()
            return .success
        }

        commandCenter.pauseCommand.addTarget { [weak self] _ in
            self?.pause()
            return .success
        }

        commandCenter.nextTrackCommand.addTarget { [weak self] _ in
            self?.skipNext()
            return .success
        }

        commandCenter.previousTrackCommand.addTarget { [weak self] _ in
            self?.skipPrevious()
            return .success
        }

        commandCenter.changePlaybackPositionCommand.isEnabled = true
        commandCenter.changePlaybackPositionCommand.addTarget { [weak self] event in
            if let event = event as? MPChangePlaybackPositionCommandEvent {
                self?.seek(to: event.positionTime)
            }
            return .success
        }
    }

    // MARK: - Backend Update
    private func updateCurrentSongBackend(songName: String) {
        guard let url = URL(string: ServiceApi.setcurrentsong) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let body: [String: String] = [
            "name": currentUserName,
            "song_name": songName,
            "playlist_name": currentPlaylistName
        ]
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        URLSession.shared.dataTask(with: request).resume()
    }
    
    // MARK: - Reset on Logout
    func reset() {
        stopPlayback()
        currentTrackTitle = ""
        currentTrackImage = ""
        currentArtist = "Mindful Melodies"
        currentDescription = ""
        currentProgress = 0
        trackDuration = 0
    }
}
