import SwiftUI
import AVFoundation

struct PlaylistView: View {
    let playlistName: String
    @State private var tracks: [AudioTrack] = []
    @State private var selectedTrack: AudioTrack?
    @State private var isNowPlayingActive = false
    @State private var isLoading = true

    @EnvironmentObject var nowPlayingManager: NowPlayingManager

    let imageBaseURL = "\(ServiceApi.baseURL)/uploads/images/"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Text("\(playlistName.capitalized) Playlist")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .padding(.top)

                if isLoading {
                    ProgressView("Loading...")
                        .padding()
                } else if tracks.isEmpty {
                    Text("No songs found.")
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Cover image (placeholder based on playlist name)
                            Image("\(playlistName.lowercased())_cover")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 180, height: 180)
                                .clipShape(Circle())
                                .padding(.top)

                            // Playlist Info
                            VStack(spacing: 4) {
                                Text("\(playlistName.capitalized) Collection")
                                    .font(.title3)
                                    .bold()
                                Text("\(tracks.count) sessions")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Text("Curated for your relaxation")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            }

                            // Playback Controls
                            HStack(spacing: 20) {
                                Button(action: {
                                    if let first = tracks.first {
                                        selectedTrack = first
                                        isNowPlayingActive = true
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

                                Button(action: {
                                    let shuffled = tracks.shuffled()
                                    if let first = shuffled.first {
                                        selectedTrack = first
                                        isNowPlayingActive = true
                                    }
                                }) {
                                    Image(systemName: "shuffle")
                                        .font(.title2)
                                        .foregroundColor(.purple)
                                }

                                Button(action: {
                                    if let random = tracks.randomElement() {
                                        selectedTrack = random
                                        isNowPlayingActive = true
                                    }
                                }) {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(.title2)
                                        .foregroundColor(.purple)
                                }
                            }
                            .padding(.horizontal)

                            // Track List
                            VStack(spacing: 16) {
                                ForEach(tracks) { track in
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
                                            Text("\(playlistName.capitalized) Sound")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }

                                        Spacer()

                                        Button {
                                            selectedTrack = track
                                            isNowPlayingActive = true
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
                }
            }
            .padding(.horizontal)
            .background(Color.white)
            .edgesIgnoringSafeArea(.bottom)
            .onAppear {
                fetchPlaylist()
            }
            .navigationDestination(isPresented: $isNowPlayingActive) {
                if let track = selectedTrack {
                    NowPlayingView(track: track)
                }
            }
        }
    }

    private func fetchPlaylist() {
        guard let encodedName = playlistName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: "\(ServiceApi.baseURL)/getplaylist.php?playlist_name=\(encodedName)") else {
            print("Invalid playlist URL")
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
            }

            guard let data = data, error == nil else {
                print("Error fetching playlist:", error?.localizedDescription ?? "Unknown error")
                return
            }

            do {
                let decoded = try JSONDecoder().decode(PlaylistResponse.self, from: data)
                DispatchQueue.main.async {
                    self.tracks = decoded.songs
                }
            } catch {
                print("JSON Decoding error:", error)
            }
        }.resume()
    }
}
