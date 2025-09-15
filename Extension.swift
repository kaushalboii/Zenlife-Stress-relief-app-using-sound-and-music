import Foundation

@MainActor
class Manager: ObservableObject {
    static let shared = Manager()
    
    // MARK: - User Info
    @Published var username: String = ""
    @Published var email: String = ""
    @Published var id: String = ""
    @Published var profileImageURL: String = "" // Made @Published
    @Published var stressPercent: Double = 0.0
    @Published var stressLevel: String = "Not assessed"
    
    // MARK: - Playlist Info
    @Published var playlists: [String: [AudioTrack]] = [:]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Liked (Favorite) Tracks
    @Published var likedTracks: [AudioTrack] = []
    
    // MARK: - Init
    private init() {
        // Load persisted values when app starts
        username = UserDefaults.standard.string(forKey: "username") ?? ""
        email = UserDefaults.standard.string(forKey: "email") ?? ""
        id = UserDefaults.standard.string(forKey: "id") ?? ""
        profileImageURL = UserDefaults.standard.string(forKey: "profileImageURL") ?? ""
    }
    
    // MARK: - Set User Info After Login
    func setUserInfo(from json: [String: Any]) {
        self.username = json["name"] as? String ?? ""
        self.email = json["email"] as? String ?? ""
        self.id = String(json["id"] as? Int ?? 0)
        
        if let imageName = json["profile_image"] as? String, !imageName.isEmpty {
            self.profileImageURL = "\(ServiceApi.baseURL)/uploads/profile_images/\(imageName)"
        } else {
            self.profileImageURL = ""
        }
        
        // Persist everything
        UserDefaults.standard.set(self.username, forKey: "username")
        UserDefaults.standard.set(self.email, forKey: "email")
        UserDefaults.standard.set(self.id, forKey: "id")
        UserDefaults.standard.set(self.profileImageURL, forKey: "profileImageURL")
    }
    
    // MARK: - Reset User Data (on logout)
    func reset() {
        username = ""
        email = ""
        id = ""
        profileImageURL = ""
        playlists = [:]
        isLoading = false
        errorMessage = nil
        likedTracks = []
        
        let keys = ["username", "email", "id", "profileImageURL"]
        for key in keys {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
    
    // MARK: - Liked Track Helpers
    func isLiked(_ track: AudioTrack) -> Bool {
        return likedTracks.contains(where: { $0.id == track.id })
    }
    
    func toggleLike(for track: AudioTrack) {
        if isLiked(track) {
            likedTracks.removeAll(where: { $0.id == track.id })
        } else {
            likedTracks.append(track)
        }
    }
    
    func setLikedTracks(_ tracks: [AudioTrack]) {
        likedTracks = tracks
    }
    
    // MARK: - Fetch Liked Songs (Favorites)
    func fetchFavorites() {
        if username.isEmpty {
            username = UserDefaults.standard.string(forKey: "username") ?? ""
        }
        
        guard !username.isEmpty else {
            print("Username not set for fetching favorites.")
            return
        }
        
        isLoading = true
        
        let urlString = "\(ServiceApi.Getlikedsong)?name=\(username)"
        guard let encodedURL = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string: encodedURL) else {
            print("Invalid favorites URL")
            isLoading = false
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
            }
            
            if let error = error {
                print("Error fetching favorites:", error)
                return
            }
            
            guard let data = data else {
                print("No data received for favorites.")
                return
            }
            
            do {
                let songs = try JSONDecoder().decode([AudioTrack].self, from: data)
                DispatchQueue.main.async {
                    self.playlists["favorites"] = songs
                    self.likedTracks = songs
                }
            } catch {
                print("Failed to decode favorites:", error)
            }
        }.resume()
    }
    
    // MARK: - Fetch Playlist by Category
    func fetchPlaylist(named playlistName: String) {
        guard var components = URLComponents(string: ServiceApi.Getplaylist) else {
            errorMessage = "Failed to build URL"
            return
        }
        
        components.queryItems = [URLQueryItem(name: "playlist_name", value: playlistName)]
        
        guard let url = components.url else {
            errorMessage = "Invalid URL"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                guard let data = data else {
                    self.errorMessage = error?.localizedDescription ?? "Unknown error"
                    return
                }
                
                do {
                    let decoded = try JSONDecoder().decode(PlaylistResponse.self, from: data)
                    if decoded.success {
                        self.playlists[playlistName] = decoded.songs
                    } else {
                        self.errorMessage = "No songs found for '\(playlistName)'"
                        self.playlists[playlistName] = []
                    }
                } catch {
                    self.errorMessage = "Failed to decode: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
    
    // MARK: - Get Playlist Based on Mood
    func getMoodBasedPlaylist(for mood: String) {
        let moodCategory = mood.lowercased()
        
        let moodToPlaylist: [String: String] = [
            "sad": "uplifting",
            "anxious": "calm",
            "happy": "energetic",
            "angry": "soothing",
            "depressed": "motivational"
        ]
        
        let playlistName = moodToPlaylist[moodCategory] ?? moodCategory
        print("Fetching playlist for mood: \(mood) → '\(playlistName)'")
        
        fetchPlaylist(named: playlistName)
    }
}
