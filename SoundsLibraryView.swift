import SwiftUI

struct SoundsLibraryView: View {
    @State private var searchText: String = ""
    @State private var searchResults: [ServerSound] = []
    @State private var isLoading = false
    @State private var isSearching = false
    @State private var selectedTrack: AudioTrack? = nil

    @ObservedObject var manager = Manager.shared

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                VStack(spacing: 16) {
                    Text("Sounds Library")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .center)

                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)

                        TextField("Search sounds or playlist...", text: $searchText)
                            .foregroundColor(.black)
                            .onSubmit {
                                searchSoundOrPlaylist()
                            }

                        if isLoading {
                            ProgressView().scaleEffect(0.7)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                }
                .padding(.top, 60)
                .padding(.horizontal)
                .padding(.bottom, 16)
                .background(Color.purple)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if isSearching {
                            Button("Back to Library") {
                                isSearching = false
                                searchResults = []
                                searchText = ""
                            }
                            .padding(.horizontal)

                            if searchResults.isEmpty {
                                Text("No results found.")
                                    .foregroundColor(.gray)
                                    .padding(.horizontal)
                            } else {
                                ForEach(searchResults) { sound in
                                    SoundRowView(sound: sound) {
                                        selectedTrack = AudioTrack(title: sound.title, path: sound.audio, image: sound.image)
                                        addToRecentlyPlayed(
                                            name: manager.username,
                                            songName: sound.title,
                                            path: sound.audio,
                                            image: sound.image
                                        )
                                    }
                                }
                            }
                        } else {
                            Text("Start by searching a playlist or sound.")
                                .foregroundColor(.gray)
                                .padding()
                        }
                    }
                }

                Spacer(minLength: 40)
            }
            .background(Color(UIColor.systemGroupedBackground))
            .edgesIgnoringSafeArea(.top)
            .navigationDestination(item: $selectedTrack) { track in
                NowPlayingView(track: track)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    func addToRecentlyPlayed(name: String, songName: String, path: String, image: String) {
        guard let url = URL(string: ServiceApi.recently_played) else { return }

        let payload: [String: Any] = [
            "name": name,
            "song_name": songName,
            "path": path,
            "image": image
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
        } catch {
            print("❌ JSON encode error: \(error)")
            return
        }

        URLSession.shared.dataTask(with: request).resume()
    }

    func searchSoundOrPlaylist() {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        isLoading = true
        isSearching = true
        searchResults = []

        let encoded = searchText.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let playlistURL = URL(string: "\(ServiceApi.Getplaylist)/getplaylist.php?playlist_name=\(encoded)")!

        URLSession.shared.dataTask(with: playlistURL) { data, _, _ in
            DispatchQueue.main.async { self.isLoading = false }

            if let data = data {
                do {
                    let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                    if let songList = json?["songs"] as? [[String: Any]] {
                        let jsonData = try JSONSerialization.data(withJSONObject: songList)
                        let songs = try JSONDecoder().decode([ServerSound].self, from: jsonData)
                        DispatchQueue.main.async { self.searchResults = songs }
                        return
                    }
                } catch {
                    print("❌ Playlist decode error: \(error)")
                }
            }

            let songURL = URL(string: "\(ServiceApi.Getsong)?song_name=\(encoded)")!
            URLSession.shared.dataTask(with: songURL) { songData, _, _ in
                DispatchQueue.main.async { self.isLoading = false }

                if let songData = songData {
                    do {
                        let json = try JSONSerialization.jsonObject(with: songData) as? [String: Any]
                        if let song = json?["song"] as? [String: Any] {
                            let jsonData = try JSONSerialization.data(withJSONObject: song)
                            let track = try JSONDecoder().decode(ServerSound.self, from: jsonData)
                            DispatchQueue.main.async { self.searchResults = [track] }
                        }
                    } catch {
                        print("❌ Song decode error: \(error)")
                    }
                }
            }.resume()
        }.resume()
    }
}

// MARK: - Row View
struct SoundRowView: View {
    let sound: ServerSound
    var playAction: () -> Void

    var body: some View {
        HStack {
            AsyncImage(url: URL(string: "\(ServiceApi.baseURL)/uploads/images/\(sound.image)")) { image in
                image.resizable()
            } placeholder: {
                Color.gray
            }
            .frame(width: 60, height: 60)
            .cornerRadius(8)

            VStack(alignment: .leading, spacing: 4) {
                Text(sound.title).fontWeight(.semibold)
                Text(sound.duration)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            Button(action: playAction) {
                Image(systemName: "play.circle.fill")
                    .foregroundColor(.purple)
                    .font(.title2)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
    }
}
#Preview {
    SoundsLibraryView()
}
