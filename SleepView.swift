//
//  SleepView.swift
//  Zenlife
//
//  Created by Agathiyan on 07/07/25.
//

import SwiftUI

struct SleepView: View {
    @ObservedObject var manager = Manager.shared

    let imageBaseURL = "\(ServiceApi.baseURL)/uploads/images/"
    let audioBaseURL = "\(ServiceApi.baseURL)/uploads/sounds/"
    let playlistKey = "sleep"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("Sleep Playlist")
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
                            Image("sleep_cover")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 160, height: 160)
                                .clipShape(Circle())
                                .padding(.top)

                            VStack(spacing: 4) {
                                Text("Sleep Sound Collection")
                                    .font(.title3)
                                    .bold()
                                Text("\(songs.count) tracks")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Text("Gentle sounds to help you sleep")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }

                            // Action Buttons
                            HStack(spacing: 20) {
                                // ▶️ Play All
                                Button(action: {
                                    if !songs.isEmpty {
                                        NowPlayingManager.shared.playQueue(tracks: songs, startIndex: 0)
                                        NowPlayingManager.shared.showNowPlaying = true
                                    }
                                }) {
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

                                // 🎲 Play One Random
                                Button(action: {
                                    if let randomTrack = songs.randomElement(),
                                       let index = songs.firstIndex(of: randomTrack) {
                                        NowPlayingManager.shared.playQueue(tracks: songs, startIndex: index)
                                        NowPlayingManager.shared.showNowPlaying = true
                                    }
                                }) {
                                    Image(systemName: "dice")
                                        .font(.title2)
                                        .foregroundColor(.gray)
                                }

                                // 🔀 Shuffle Playlist
                                Button(action: {
                                    let shuffled = songs.shuffled()
                                    if !shuffled.isEmpty {
                                        NowPlayingManager.shared.playQueue(tracks: shuffled, startIndex: 0)
                                        NowPlayingManager.shared.showNowPlaying = true
                                    }
                                }) {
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
                                            Text("Sleep Sound")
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
    SleepView()
}
