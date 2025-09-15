import SwiftUI

// MARK: - Dashboard with Mini Player Overlay
struct DashboardWithMiniPlayer: View {
    @EnvironmentObject var nowPlayingManager: NowPlayingManager
    @State private var isExpanded = false
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        ZStack {
            // Main content
            DashboardView()

            // Mini Player Overlay
            VStack {
                Spacer()
                if let _ = nowPlayingManager.currentTrack {
                    MiniPlayerView(isExpanded: $isExpanded)
                        .padding(.bottom, 10)
                        .onTapGesture {
                            withAnimation(.spring()) {
                                isExpanded = true
                            }
                        }
                        .transition(.move(edge: .bottom))
                }
            }

            // Full-Screen Player
            if isExpanded, let track = nowPlayingManager.currentTrack {
                NowPlayingView(track: track, queue: nowPlayingManager.queue, isExpanded: $isExpanded)
                    .offset(y: dragOffset)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                if value.translation.height > 0 {
                                    dragOffset = value.translation.height
                                }
                            }
                            .onEnded { value in
                                if value.translation.height > 200 {
                                    // Collapse to mini-player
                                    withAnimation(.spring()) {
                                        isExpanded = false
                                        dragOffset = 0
                                    }
                                } else {
                                    // Snap back to full-screen
                                    withAnimation(.spring()) {
                                        dragOffset = 0
                                    }
                                }
                            }
                    )
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
            }
        }
        .animation(.spring(), value: isExpanded)
    }
}

// MARK: - Preview
#Preview {
    DashboardWithMiniPlayer()
        .environmentObject(NowPlayingManager.shared)
}
