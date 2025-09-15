//
//  StressReliefView.swift
//  Zenlife
//
//  Created by Agathiyan on 07/07/25.
//

import SwiftUI

struct StressReliefView: View {
    @ObservedObject var manager = Manager.shared

    let imageBaseURL = "\(ServiceApi.baseURL)/uploads/images/"
    let playlistKey = "relief"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("Stress Relief")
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
                            Image("relief_cover")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 160, height: 160)
                                .clipShape(Circle())
                                .padding(.top)

                            VStack(spacing: 4) {
                                Text("Relaxing Sounds")
                                    .font(.title3)
                                    .bold()
                                Text("\(songs.count) tracks")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Text("Release tension and feel calm")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }

                            // Playback Controls
                            HStack(spacing: 20) {
                                // ▶️ Play All
                                Button {
                                    if !songs.isEmpty {
                                        NowPlayingManager.shared.playQueue(tracks: songs, startIndex: 0)
                                        NowPlayingManager.shared.showNowPlaying = true
                                    }
                                } label: {
                                    HStack {
                                        Image(systemName: "play.fill")
                                        Text("Play All")
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .background(Color.green)
                                    .cornerRadius(24)
                                }

                                // 🎲 Random Track
                                Button {
                                    if let randomTrack = songs.randomElement(),
                                       let index = songs.firstIndex(of: randomTrack) {
                                        NowPlayingManager.shared.playQueue(tracks: songs, startIndex: index)
                                        NowPlayingManager.shared.showNowPlaying = true
                                    }
                                } label: {
                                    Image(systemName: "arrow.2.squarepath")
                                        .font(.title2)
                                        .foregroundColor(.gray)
                                }

                                // 🔀 Shuffle Playlist
                                Button {
                                    let shuffled = songs.shuffled()
                                    if !shuffled.isEmpty {
                                        NowPlayingManager.shared.playQueue(tracks: shuffled, startIndex: 0)
                                        NowPlayingManager.shared.showNowPlaying = true
                                    }
                                } label: {
                                    Image(systemName: "shuffle")
                                        .font(.title2)
                                        .foregroundColor(.gray)
                                }
                            }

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
                                            Text("Stress Relief")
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
                                                .foregroundColor(.green)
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
            .onAppear {
                if manager.playlists[playlistKey] == nil {
                    manager.fetchPlaylist(named: playlistKey)
                }
            }
        }
    }
}

#Preview {
    StressReliefView()
}
