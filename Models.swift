import Foundation
import SwiftUI

// MARK: - Audio Track Model
struct AudioTrack: Identifiable, Decodable, Hashable {
    let id: UUID = UUID()
    let title: String
    let path: String
    let image: String

    private enum CodingKeys: String, CodingKey {
        case title, path, image
    }
}

// MARK: - Playlist Response
struct PlaylistResponse: Decodable {
    let success: Bool
    let playlist_name: String
    let songs: [AudioTrack]
}

// MARK: - ServerSound Model
struct ServerSound: Identifiable, Decodable {
    var id = UUID()
    let title: String
    let audio: String
    let image: String
    let duration: String

    enum CodingKeys: String, CodingKey {
        case title, audio = "path", image
        case song_name, audio_file, image_file
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        if let title = try? container.decode(String.self, forKey: .title) {
            self.title = title
            self.audio = try container.decode(String.self, forKey: .audio)
            self.image = try container.decode(String.self, forKey: .image)
        } else {
            self.title = try container.decode(String.self, forKey: .song_name)
            self.audio = try container.decode(String.self, forKey: .audio_file)
            self.image = try container.decode(String.self, forKey: .image_file)
        }

        self.duration = "Unknown"
    }
}

// MARK: - Audio Track Row View (Reusable Component)
struct AudioTrackRow: View {
    let track: AudioTrack

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(track.title)
                    .font(.headline)
                Text(track.path)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Stress Survey Model
struct StressSurvey: Codable {
    let id: Int
    let name: String
    let stress_level: String
    let sleep_quality: String
    let tension_level: String
    let energy_level: String
    let stress_source: String
    let submitted_at: String
}

struct SurveyResponse: Codable {
    let success: Bool
    let entries: [StressSurvey]
}

struct WaveAnimationView: View {
    var isPlaying: Bool
    @State private var animate = false

    var body: some View {
        ZStack {
            ForEach(0..<4) { i in
                Circle()
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [
                                Color.purple.opacity(0.5),
                                Color.blue.opacity(0.4)
                            ]),
                            center: .center
                        ),
                        lineWidth: 3
                    )
                    .frame(width: 240 + CGFloat(i * 40), height: 240 + CGFloat(i * 40))
                    .scaleEffect(animate ? 1.3 : 0.8)
                    .opacity(animate ? 0 : 0.5)
                    .animation(
                        Animation.easeInOut(duration: 2.5)
                            .repeatForever()
                            .delay(Double(i) * 0.6),
                        value: animate
                    )
            }
        }
        .onAppear { animate = true }
        .onChange(of: isPlaying) { _, _ in
            // Two-parameter version (iOS 17+)
            withAnimation(.easeInOut(duration: 1.5).repeatForever()) {
                animate = isPlaying
            }
        }
    }
}

