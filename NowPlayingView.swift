import SwiftUI

let audioBaseURL = "\(ServiceApi.baseURL)/uploads/sounds/"
let imageBaseURL = "\(ServiceApi.baseURL)/uploads/images/"

struct NowPlayingView: View {
    let track: AudioTrack
    var queue: [AudioTrack] = []

    @ObservedObject var manager = NowPlayingManager.shared
    @Binding var isExpanded: Bool

    @State private var currentIndex: Int = 0
    @State private var currentTipIndex = 0
    @State private var dragOffset: CGFloat = 0

    private let tips = [
        "Take deep breaths while listening",
        "Close your eyes and focus on the rhythm",
        "Relax your shoulders and release tension",
        "Visualize a peaceful place",
        "Smile gently and feel calm",
        "Let go of stressful thoughts",
        "Sync your breathing with the music",
        "Feel gratitude for this moment",
        "Focus only on the sound",
        "Be present and enjoy the journey"
    ]

    init(track: AudioTrack, queue: [AudioTrack] = [], isExpanded: Binding<Bool>? = nil) {
        self.track = track
        self.queue = queue
        self._isExpanded = isExpanded ?? .constant(true)
    }

    var body: some View {
        VStack(spacing: 24) {
            // MARK: - Close Button at Top-Left
            HStack {
                Button(action: {
                    manager.stopPlayback()
                    withAnimation(.spring()) {
                        isExpanded = false
                    }
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.purple)
                                .shadow(color: Color.black.opacity(0.25), radius: 4, x: 0, y: 2)
                        )
                }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap { $0.windows }
                .first?.safeAreaInsets.top ?? 20)

            // Album Art with Beat Animation
            ZStack {
                BeatAnimationView(isPlaying: manager.isPlaying)

                AsyncImage(url: URL(string: imageBaseURL + manager.currentTrackImage)) { image in
                    image.resizable()
                } placeholder: {
                    ProgressView()
                }
                .aspectRatio(contentMode: .fill)
                .frame(width: 220, height: 220)
                .clipShape(Circle())
                .shadow(radius: 10)
            }

            // Track Info
            VStack(spacing: 4) {
                Text(manager.currentTrackTitle)
                    .font(.title3)
                    .fontWeight(.bold)
                Text("Now Playing")
                    .foregroundColor(.gray)
                Text(manager.currentArtist)
                    .font(.footnote)
                    .foregroundColor(.gray)
            }

            // Progress Bar
            VStack {
                GeometryReader { geo in
                    ZStack {
                        Slider(
                            value: Binding(
                                get: { manager.currentProgress },
                                set: { newValue in manager.currentProgress = newValue }
                            ),
                            in: 0...max(manager.trackDuration, 1),
                            onEditingChanged: { editing in
                                if !editing { manager.seek(to: manager.currentProgress) }
                            }
                        )
                        .accentColor(.purple)
                        .frame(height: 40)

                        Color.clear
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onEnded { value in
                                        let tapX = value.location.x
                                        let width = geo.size.width
                                        let percent = min(max(tapX / width, 0), 1)
                                        let newTime = percent * manager.trackDuration
                                        manager.currentProgress = newTime
                                        manager.seek(to: newTime)
                                    }
                            )
                    }
                }
                .frame(height: 40)

                HStack {
                    Text(formatTime(manager.currentProgress))
                    Spacer()
                    Text(formatTime(manager.trackDuration))
                }
                .font(.caption)
                .foregroundColor(.gray)
            }
            .padding(.horizontal)

            // Playback Controls
            HStack(spacing: 40) {
                Button { manager.seek(to: max(manager.currentProgress - 10, 0)) } label: {
                    Image(systemName: "gobackward.10")
                        .font(.title2)
                        .foregroundColor(.black)
                }

                Button { manager.togglePlayPause() } label: {
                    Image(systemName: manager.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title2)
                        .padding()
                        .background(Color.purple)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }

                Button { manager.seek(to: min(manager.currentProgress + 10, manager.trackDuration)) } label: {
                    Image(systemName: "goforward.10")
                        .font(.title2)
                        .foregroundColor(.black)
                }
            }

            // Tip Section
            VStack(spacing: 8) {
                Text("Relaxing Thought")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.black)

                Text(tips[currentTipIndex])
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .animation(.easeInOut(duration: 0.8), value: currentTipIndex)

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: isExpanded ? .infinity : 80)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(isExpanded ? 0 : 16)
        .offset(y: dragOffset)
        .scaleEffect(isExpanded ? 1 : 0.95, anchor: .bottom)
        .opacity(isExpanded ? 1 : 0.95)
        .gesture(
            DragGesture()
                .onChanged { value in
                    if value.translation.height > 0 { dragOffset = value.translation.height }
                }
                .onEnded { value in
                    if value.translation.height > 200 {
                        withAnimation(.spring()) { isExpanded = false; dragOffset = 0 }
                    } else {
                        withAnimation(.spring()) { dragOffset = 0 }
                    }
                }
        )
        .edgesIgnoringSafeArea(.all)
        .onAppear { startPlaybackOnce(); startTipRotation() }
    }

    private func startPlaybackOnce() {
        if manager.currentTrack?.id != track.id {
            currentIndex = queue.firstIndex(where: { $0.id == track.id }) ?? 0
            let current = queue.isEmpty ? track : queue[currentIndex]
            manager.playTrack(
                title: current.title,
                image: current.image,
                audioPath: current.path,
                artist: "Mindful Melodies",
                description: "Stress Relief Session"
            )
        }
    }

    private func startTipRotation() {
        Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            withAnimation { currentTipIndex = (currentTipIndex + 1) % tips.count }
        }
    }

    private func formatTime(_ seconds: Double) -> String {
        String(format: "%02d:%02d", Int(seconds)/60, Int(seconds)%60)
    }
}

// MARK: - Beat Animation
struct BeatAnimationView: View {
    var isPlaying: Bool
    @State private var animate = false

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .strokeBorder(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.purple.opacity(0.6),
                                Color.blue.opacity(0.3),
                                Color.clear
                            ]),
                            center: .center,
                            startRadius: 50,
                            endRadius: 200
                        ),
                        lineWidth: 8
                    )
                    .frame(width: 260 + CGFloat(i * 50), height: 260 + CGFloat(i * 50))
                    .scaleEffect(animate ? 1.2 : 0.9)
                    .opacity(animate ? 0.3 : 0.6)
                    .animation(
                        Animation.easeInOut(duration: 2.5)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.6),
                        value: animate
                    )
            }
        }
        .onAppear { if isPlaying { animate = true } }
        .onChange(of: isPlaying) { _, newValue in animate = newValue }
    }
}

#Preview {
    NowPlayingView(
        track: AudioTrack(
            title: "Otjanbird Pt. I",
            path: "1751452242_Otjanbird-Pt.-I.mp3",
            image: "1751452242_Sleep.jpg"
        ),
        queue: [
            AudioTrack(
                title: "Otjanbird Pt. I",
                path: "1751452242_Otjanbird-Pt.-I.mp3",
                image: "1751452242_Sleep.jpg"
            )
        ],
        isExpanded: .constant(true)
    )
}
