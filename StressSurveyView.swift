import SwiftUI

struct StressSurveyView: View {
    @Environment(\.dismiss) var dismiss

    @State private var selectedStressLevel = ""
    @State private var selectedSleepQuality = ""
    @State private var selectedTension = ""
    @State private var selectedEnergy = ""
    @State private var selectedStressSource = ""
    @State private var message = ""
    @State private var navigateToPlaylist = false
    @State private var targetPlaylist = ""
    @State private var isLoading = false

    var onProgressUpdate: ((Double) -> Void)? = nil
    var onSurveyComplete: ((Double, String) -> Void)? = nil  // New callback for stress level

    let username = "\(Manager.shared.username)"

    let stressLevels = ["Low", "Medium", "High"]
    let sleepOptions = ["Very well", "Okay", "Not great", "Barely slept"]
    let tensionLevels = ["None", "Slight", "Moderate", "Severe"]
    let energyLevels = ["Very Low", "Low", "Moderate", "High", "Very High"]
    let stressSources = ["Work", "Relationships", "Health", "Personal"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 26) {
                    // Intro
                    VStack(spacing: 10) {
                        Text("How are you feeling today?")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .multilineTextAlignment(.center)

                        Text("Answer these simple questions to help us understand your stress level")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top)

                    // Stress Level Question
                    QuestionBox(title: "How would you rate your current stress level?") {
                        HStack(spacing: 80) {
                            ForEach(stressLevels, id: \.self) { level in
                                VStack {
                                    Image(systemName: level == "Low" ? "face.smiling" : (level == "Medium" ? "face.smiling.inverse" : "face.dashed"))
                                        .font(.title2)
                                        .padding()
                                        .background(selectedStressLevel == level ? Color.purple.opacity(0.2) : Color.clear)
                                        .cornerRadius(12)

                                    Text(level)
                                        .font(.subheadline)
                                }
                                .onTapGesture {
                                    selectedStressLevel = level
                                    updateSurveyProgress()
                                }
                            }
                        }
                    }

                    // Sleep Quality Question
                    QuestionBox(title: "How well did you sleep last night?") {
                        VStack(spacing: 12) {
                            ForEach(sleepOptions, id: \.self) { option in
                                OptionButton(title: option, isSelected: selectedSleepQuality == option) {
                                    selectedSleepQuality = option
                                    updateSurveyProgress()
                                }
                            }
                        }
                    }

                    // Tension Question
                    QuestionBox(title: "Are you experiencing any physical tension?") {
                        VStack(spacing: 12) {
                            ForEach(tensionLevels, id: \.self) { level in
                                OptionButton(title: level, isSelected: selectedTension == level) {
                                    selectedTension = level
                                    updateSurveyProgress()
                                }
                            }
                        }
                    }

                    // Energy Level Question
                    QuestionBox(title: "How is your energy level right now?") {
                        VStack(spacing: 12) {
                            ForEach(energyLevels, id: \.self) { level in
                                OptionButton(title: level, isSelected: selectedEnergy == level) {
                                    selectedEnergy = level
                                    updateSurveyProgress()
                                }
                            }
                        }
                    }

                    // Stress Source Question
                    QuestionBox(title: "What's your main source of stress today?") {
                        LazyVGrid(columns: [GridItem(), GridItem()], spacing: 12) {
                            ForEach(stressSources, id: \.self) { source in
                                OptionButton(title: source, isSelected: selectedStressSource == source) {
                                    selectedStressSource = source
                                    updateSurveyProgress()
                                }
                            }
                        }
                    }

                    // Submit Button
                    Button(action: submitSurvey) {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple)
                                .cornerRadius(12)
                        } else {
                            Text("Continue")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple)
                                .cornerRadius(12)
                        }
                    }
                    .padding(.top)

                    if !message.isEmpty {
                        Text(message)
                            .foregroundColor(.green)
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                            .padding()
                    }
                }
                .padding()
                .navigationDestination(isPresented: $navigateToPlaylist) {
                    PlaylistView(playlistName: targetPlaylist)
                }
            }
        }
    }

    // MARK: - Progress Update
    func updateSurveyProgress() {
        let answered = [
            !selectedStressLevel.isEmpty,
            !selectedSleepQuality.isEmpty,
            !selectedTension.isEmpty,
            !selectedEnergy.isEmpty,
            !selectedStressSource.isEmpty
        ].filter { $0 }.count

        let progress = Double(answered) / 5.0
        onProgressUpdate?(progress)
    }

    // MARK: - Submit Survey
    func submitSurvey() {
        isLoading = true
        message = ""
        let url = URL(string: ServiceApi.survey)!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let body: [String: Any] = [
            "name": username,
            "stress_level": selectedStressLevel,
            "sleep_quality": selectedSleepQuality,
            "tension_level": selectedTension,
            "energy_level": selectedEnergy,
            "stress_source": selectedStressSource
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        URLSession.shared.dataTask(with: request) { data, _, _ in
            if let _ = data {
                updateProgress()
            } else {
                DispatchQueue.main.async {
                    message = "Failed to submit"
                    isLoading = false
                }
            }
        }.resume()
    }

    // MARK: - Update Progress API & Trigger Playlist
    func updateProgress() {
        let progressUrl = URL(string: ServiceApi.update_progress)!
        var request = URLRequest(url: progressUrl)
        request.httpMethod = "POST"
        let progressData: [String: Any] = [
            "name": username,
            "stress_level": selectedStressLevel,
            "sleep_quality": selectedSleepQuality,
            "tension_level": selectedTension,
            "energy_level": selectedEnergy,
            "stress_source": selectedStressSource
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: progressData)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        URLSession.shared.dataTask(with: request) { _, _, _ in
            DispatchQueue.main.async {
                self.targetPlaylist = determinePlaylist()
                
                // Initialize the mini player
                let tracks = getTracks(for: self.targetPlaylist)
                NowPlayingManager.shared.setQueue(tracks: tracks, autoPlay: false)
                
                // Compute stress percentage
                let stressPercent: Double
                switch self.selectedStressLevel {
                case "Low": stressPercent = 0.3
                case "Medium": stressPercent = 0.6
                case "High": stressPercent = 1.0
                default: stressPercent = 0.0
                }

                // Store in Manager.shared for global access
                Manager.shared.stressPercent = stressPercent
                Manager.shared.stressLevel = self.selectedStressLevel

                // Trigger survey completion callback
                onSurveyComplete?(stressPercent, self.selectedStressLevel)
                
                self.isLoading = false
                self.navigateToPlaylist = true
            }
        }.resume()
    }

    // MARK: - Playlist Logic
    func determinePlaylist() -> String {
        if selectedStressLevel == "High" || selectedTension == "Severe" {
            return "Relief"
        } else if selectedEnergy == "Very Low" || selectedSleepQuality == "Barely slept" {
            return "Sleep"
        } else if selectedStressSource == "Relationships" {
            return "Emotional Healing"
        } else if selectedStressLevel == "Medium" {
            return "Meditation"
        } else {
            return "Relaxation"
        }
    }

    // MARK: - Fetch tracks for playlist
    func getTracks(for playlistName: String) -> [AudioTrack] {
        // Replace this with your actual API call or local playlist data
        return [
            AudioTrack(title: "Track 1", path: "track1.mp3", image: "track1.jpg"),
            AudioTrack(title: "Track 2", path: "track2.mp3", image: "track2.jpg")
        ]
    }
}

// MARK: - Reusable UI components
struct QuestionBox<Content: View>: View {
    let title: String
    let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
            content()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

struct OptionButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Text(title)
            .font(.subheadline)
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.purple.opacity(0.4) : Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
            .onTapGesture {
                action()
            }
    }
}

#Preview {
    StressSurveyView()
}
