import SwiftUI

struct HappyVibesView: View {
    @ObservedObject var manager = Manager.shared

    let imageBaseURL = "\(ServiceApi.baseURL)/uploads/images/"
    let playlistKey = "HappyVibes"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("Happy Vibes")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .padding(.top)

                if manager.isLoading {
                    ProgressView("Loading...")
                        .padding()
                } else if let songs = manager.playlists[playlistKey], songs.isEmpty {
                    Text("No tracks found.")
                        .foregroundColor(.gray)
                        .padding()
                } else if let songs = manager.playlists[playlistKey] {
                   
                        VStack(spacing: 20) {
                            // Playlist cover
                            Image("happy_cover")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 160, height: 160)
                                .clipShape(Circle())
                                .padding(.top)

                            VStack(spacing: 4) {
                                Text("Feel-Good Tracks")
                                    .font(.title3)
                                    .bold()
                                Text("\(songs.count) tracks")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Text("Boost your mood with upbeat tunes")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }

                            // Playback Controls
                            HStack(spacing: 20) {
                                // ▶️ Play All
                                Button {
                                    guard !songs.isEmpty else { return }
                                    NowPlayingManager.shared.playQueue(tracks: songs, startIndex: 0)
                                    NowPlayingManager.shared.showNowPlaying = true
                                } label: {
                                    HStack {
                                        Image(systemName: "play.fill")
                                        Text("Play All")
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .background(Color.orange)
                                    .cornerRadius(24)
                                }

                                // 🎲 Play Random
                                Button {
                                    guard !songs.isEmpty else { return }
                                    let randomIndex = Int.random(in: 0..<songs.count)
                                    NowPlayingManager.shared.playQueue(tracks: songs, startIndex: randomIndex)
                                    NowPlayingManager.shared.showNowPlaying = true
                                } label: {
                                    Image(systemName: "dice")
                                        .font(.title2)
                                        .foregroundColor(.gray)
                                }

                                // 🔀 Shuffle Playlist
                                Button {
                                    guard !songs.isEmpty else { return }
                                    let shuffled = songs.shuffled()
                                    NowPlayingManager.shared.playQueue(tracks: shuffled, startIndex: 0)
                                    NowPlayingManager.shared.showNowPlaying = true
                                } label: {
                                    Image(systemName: "shuffle")
                                        .font(.title2)
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding(.horizontal)

                            ScrollView {
                            // Track List
                            VStack(spacing: 16) {
                                ForEach(songs) { track in
                                    HStack {
                                        AsyncImage(url: URL(string: imageBaseURL + track.image)) { image in
                                            image.resizable()
                                        } placeholder: {
                                            Color.gray
                                        }
                                        .frame(width: 50, height: 50)
                                        .cornerRadius(6)

                                        VStack(alignment: .leading) {
                                            Text(track.title)
                                                .fontWeight(.medium)
                                            Text("Happy Vibes")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }

                                        Spacer()

                                        Button {
                                            if let index = songs.firstIndex(of: track) {
                                                NowPlayingManager.shared.playQueue(tracks: songs, startIndex: index)
                                                NowPlayingManager.shared.showNowPlaying = true
                                            }
                                        } label: {
                                            Image(systemName: "play.circle.fill")
                                                .font(.title2)
                                                .foregroundColor(.orange)
                                        }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            .padding(.top)
                        }
                        .padding(.bottom, 20)
                    }
                } else {
                    Text("Loading tracks...")
                        .foregroundColor(.gray)
                        .padding()
                }
            }
            .padding(.horizontal)
            .background(Color.white)
            .edgesIgnoringSafeArea(.bottom)
            .onAppear {
                if manager.playlists[playlistKey] == nil {
                    manager.fetchPlaylist(named: playlistKey)
                }
            }
        }
    }
}

#Preview {
    HappyVibesView()
}
