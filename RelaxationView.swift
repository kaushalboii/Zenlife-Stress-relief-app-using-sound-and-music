//
//  RelaxationView.swift
//  Zenlife
//
//  Created by Agathiyan on 07/07/25.
//

import SwiftUI

struct RelaxationView: View {
    @ObservedObject var manager = Manager.shared

    let imageBaseURL = "\(ServiceApi.baseURL)/uploads/images/"
    let playlistKey = "relaxation"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("Relaxation Playlist")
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
                            Image("relax_cover")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 160, height: 160)
                                .clipShape(Circle())
                                .padding(.top)

                            // Info
                            VStack(spacing: 4) {
                                Text("Evening Relaxation Collection")
                                    .font(.title3)
                                    .bold()
                                Text("\(songs.count) sessions")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Text("Unwind with gentle sounds")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }

                            // Control Buttons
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
                                    .background(Color.purple)
                                    .cornerRadius(24)
                                }

                                // 🔀 Shuffle Play
                                Button {
                                    let shuffled = songs.shuffled()
                                    if !shuffled.isEmpty {
                                        NowPlayingManager.shared.playQueue(tracks: shuffled, startIndex: 0)
                                        NowPlayingManager.shared.showNowPlaying = true
                                    }
                                } label: {
                                    Image(systemName: "shuffle")
                                        .font(.title2)
                                        .foregroundColor(.purple)
                                }

                                // 🎲 Random Play
                                Button {
                                    if let randomTrack = songs.randomElement(),
                                       let index = songs.firstIndex(of: randomTrack) {
                                        NowPlayingManager.shared.playQueue(tracks: songs, startIndex: index)
                                        NowPlayingManager.shared.showNowPlaying = true
                                    }
                                } label: {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(.title2)
                                        .foregroundColor(.purple)
                                }
                            }
                            .padding(.horizontal)

                            ScrollView {
                            // Track list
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
                                            Text("Relaxation Sound")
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
            .onAppear {
                if manager.playlists[playlistKey] == nil {
                    manager.fetchPlaylist(named: playlistKey)
                }
            }
        }
    }
}

#Preview {
    RelaxationView()
}
