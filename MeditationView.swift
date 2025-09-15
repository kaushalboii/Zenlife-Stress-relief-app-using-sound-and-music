import SwiftUI

struct MeditationView: View {
    @ObservedObject var manager = Manager.shared

    let imageBaseURL = "\(ServiceApi.baseURL)/uploads/images/"
    let playlistKey = "meditation"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("Meditation Playlist")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .padding(.top)

                if manager.isLoading {
                    ProgressView("Loading...")
                        .padding()
                } else if let songs = manager.playlists[playlistKey], songs.isEmpty {
                    Text("No songs found.")
                        .foregroundColor(.gray)
                        .padding()
                } else if let songs = manager.playlists[playlistKey] {
                   
                        VStack(spacing: 20) {
                            // Cover image
                            Image("meditation_cover")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 160, height: 160)
                                .clipShape(Circle())
                                .padding(.top)

                            VStack(spacing: 4) {
                                Text("Meditation Playlist")
                                    .font(.title3)
                                    .bold()
                                Text("\(songs.count) sessions")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Text("Relax your mind and body")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }

                            // Action Buttons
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
                                    .background(Color.purple)
                                    .cornerRadius(24)
                                }

                                // 🎲 Random Track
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
                                ForEach(songs) { song in
                                    HStack {
                                        AsyncImage(url: URL(string: imageBaseURL + song.image)) { image in
                                            image.resizable()
                                        } placeholder: {
                                            Color.gray
                                        }
                                        .frame(width: 50, height: 50)
                                        .cornerRadius(6)

                                        VStack(alignment: .leading) {
                                            Text(song.title)
                                                .fontWeight(.medium)
                                            Text("Meditation Sound")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }

                                        Spacer()

                                        Button {
                                            if let index = songs.firstIndex(of: song) {
                                                NowPlayingManager.shared.playQueue(tracks: songs, startIndex: index)
                                                NowPlayingManager.shared.showNowPlaying = true
                                            }
                                        } label: {
                                            Image(systemName: "play.circle.fill")
                                                .font(.title2)
                                                .foregroundColor(.purple)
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
                    Text("Loading songs...")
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
    MeditationView()
}
