import SwiftUI

struct MiniPlayerView: View {
    @Binding var isExpanded: Bool
    @ObservedObject var manager = NowPlayingManager.shared

    var body: some View {
        // Only show mini-player if there is a current track
        if let _ = manager.currentTrack {
            HStack(spacing: 12) {
                // Track Image
                AsyncImage(url: URL(string: "\(ServiceApi.baseURL)/uploads/images/\(manager.currentTrackImage)")) { image in
                    image.resizable()
                } placeholder: {
                    Color.gray
                }
                .frame(width: 50, height: 50)
                .cornerRadius(8)

                // Track Title & Artist
                VStack(alignment: .leading, spacing: 2) {
                    Text(manager.currentTrackTitle)
                        .font(.headline)
                        .lineLimit(1)
                    Text(manager.currentArtist)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(1)
                }

                Spacer()

                // Playback Controls: Previous / Play-Pause / Next
                HStack(spacing: 16) {
                    Button(action: { manager.skipPrevious() }) {
                        Image(systemName: "backward.fill")
                            .font(.title2)
                            .foregroundColor(.purple)
                    }

                    Button(action: { manager.togglePlayPause() }) {
                        Image(systemName: manager.isPlaying ? "pause.fill" : "play.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Color.purple)
                            .clipShape(Circle())
                    }

                    Button(action: { manager.skipNext() }) {
                        Image(systemName: "forward.fill")
                            .font(.title2)
                            .foregroundColor(.purple)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(
                Color(UIColor.systemBackground) // solid background, no blur
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            )
            .onTapGesture {
                withAnimation(.spring()) { isExpanded = true }
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .animation(.easeInOut, value: manager.currentTrack)
        }
    }
}
