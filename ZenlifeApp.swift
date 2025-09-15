import SwiftUI
import AVFoundation

@main
struct ZenlifeApp: App {
    // MARK: - App State
    @StateObject private var nowPlayingManager = NowPlayingManager.shared
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @AppStorage("isAdminLoggedIn") private var isAdminLoggedIn: Bool = false
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    @State private var isExpanded = false // Controls full-screen NowPlayingView

    init() {
        // ✅ Ensure audio session is set for background playback at app launch
        configureAudioSession()
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                // MARK: - Main Navigation
                Group {
                    if isAdminLoggedIn {
                        AddNewTrackView()
                            .environmentObject(nowPlayingManager)
                    } else if isLoggedIn {
                        DashboardWithMiniPlayer()
                            .environmentObject(nowPlayingManager)
                    } else {
                        ZenlifeWelcomeView()
                            .environmentObject(nowPlayingManager)
                    }
                }
                .preferredColorScheme(isDarkMode ? .dark : .light)

                // MARK: - Mini Player Overlay
                VStack {
                    Spacer()
                    if nowPlayingManager.currentTrack != nil {
                        MiniPlayerView(isExpanded: $isExpanded)
                            .padding(.bottom, 10)
                            .transition(.move(edge: .bottom))
                    }
                }
            }
            // MARK: - Full Screen Now Playing
            .fullScreenCover(isPresented: $isExpanded) {
                if let track = nowPlayingManager.currentTrack {
                    NowPlayingView(track: track,
                                   queue: nowPlayingManager.queue,
                                   isExpanded: $isExpanded)
                        .edgesIgnoringSafeArea(.all)
                }
            }
        }
    }

    // MARK: - Configure Audio Session for Background Playback
    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [])
            try session.setActive(true)
            print("✅ Background audio session configured at app launch")
        } catch {
            print("❌ Failed to set audio session at launch: \(error)")
        }
    }
}
