import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var nowPlayingManager: NowPlayingManager
    @State private var selectedMood: String = ""
    @State private var navigateToSleep = false
    @State private var navigateToMeditation = false
    @State private var navigateToFocus = false
    @State private var navigateToRelax = false
    @State private var navigateToLibrary = false
    @State private var navigateToNature = false
    @State private var navigateToClassical = false
    @State private var navigateToAmbient = false
    @State private var navigateToGuided = false
    @State private var navigateToHappyVibes = false
    @State private var navigateToDeepFocus = false
    @State private var navigateToPeacefulSleep = false
    @State private var navigateToStressRelief = false
    @State private var navigateToProfile = false

    @ObservedObject var manager = Manager.shared

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {

                    // Header with Greeting & Profile
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Heyy, \(manager.username)")
                                .font(.system(.title, design: .rounded))
                                .fontWeight(.bold)
                            Text("How are you feeling today?")
                                .foregroundColor(.gray)
                                .font(.subheadline)
                        }

                        Spacer()

                        HStack(spacing: 16) {
                            // Search Button
                            Button(action: { navigateToLibrary = true }) {
                                Image(systemName: "magnifyingglass")
                                    .font(.title2)
                                    .foregroundColor(.purple)
                            }

                            // Profile Navigation
                            NavigationLink(destination: ProfileView()) {
                                ZStack(alignment: .bottomTrailing) {
                                    let urlString = manager.profileImageURL.trimmingCharacters(in: .whitespaces)
                                    if !urlString.isEmpty, let url = URL(string: urlString) {
                                        AsyncImage(url: url) { image in
                                            image.resizable()
                                                 .scaledToFill()
                                        } placeholder: {
                                            ProgressView()
                                        }
                                        .frame(width: 48, height: 48)
                                        .clipShape(Circle())
                                    } else {
                                        Image(systemName: "person.crop.circle.fill")
                                            .resizable()
                                            .scaledToFit()
                                            .padding(6)
                                            .frame(width: 48, height: 48)
                                            .foregroundColor(.purple)
                                            .background(Color.white)
                                            .clipShape(Circle())
                                            .shadow(radius: 2)
                                    }

                                    Image(systemName: "gearshape.fill")
                                        .foregroundColor(.white)
                                        .padding(1)
                                        .background(Color.purple)
                                        .clipShape(Circle())
                                        .shadow(radius: 1)
                                        .offset(x: 6, y: 6)
                                }
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)

                    // Mood Selector
                    HStack(spacing: 65) {
                        MoodIcon(title: "Happy", icon: "face.smiling", isSelected: selectedMood == "Happy") {
                            selectedMood = "Happy"
                            saveMoodToBackend("Happy")
                        }
                        MoodIcon(title: "Neutral", icon: "face.smiling", isSelected: selectedMood == "Neutral") {
                            selectedMood = "Neutral"
                            saveMoodToBackend("Neutral")
                        }
                        MoodIcon(title: "Stressed", icon: "face.dashed", isSelected: selectedMood == "Stressed") {
                            selectedMood = "Stressed"
                            saveMoodToBackend("Stressed")
                        }
                    }
                    .padding(.horizontal)

                    // Live Note Section
                    VStack(alignment: .leading, spacing: 12) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Live Note")
                                .foregroundColor(.white)
                                .font(.headline)
                            LiveNoteView()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.purple.opacity(0.9), Color.purple.opacity(0.7)]),
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .cornerRadius(20)
                    }
                    .padding(.horizontal)

                    // First Category Grid
                    Text("Categories")
                        .font(.headline)
                        .padding(.horizontal)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        Button(action: { navigateToSleep = true }) { SFCategoryItem(title: "Sleep", icon: "moon.fill") }
                        Button(action: { navigateToMeditation = true }) { SFCategoryItem(title: "Meditation", icon: "brain.head.profile") }
                        Button(action: { navigateToFocus = true }) { SFCategoryItem(title: "Focus", icon: "eye.fill") }
                        Button(action: { navigateToRelax = true }) { SFCategoryItem(title: "Relaxation", icon: "wind") }
                    }
                    .padding(.horizontal)

                    // Library Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Your Library")
                                .font(.headline)
                            Spacer()
                            Button(action: { navigateToLibrary = true }) {
                                Image(systemName: "magnifyingglass")
                            }
                        }

                        Button(action: { navigateToNature = true }) { LibraryItem(title: "Nature Sounds") }
                        Button(action: { navigateToClassical = true }) { LibraryItem(title: "Classical Music") }
                        Button(action: { navigateToAmbient = true }) { LibraryItem(title: "Ambient Sounds") }
                        Button(action: { navigateToGuided = true }) { LibraryItem(title: "Guided Meditation") }
                    }
                    .padding(.horizontal)

                    // Second Category Grid
                    Text("Categories")
                        .font(.headline)
                        .padding(.horizontal)

                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                        Button(action: { navigateToHappyVibes = true }) { SFCategoryItem(title: "Happy Vibes", icon: "sun.max.fill") }
                        Button(action: { navigateToDeepFocus = true }) { SFCategoryItem(title: "Deep Focus", icon: "eye.fill") }
                        Button(action: { navigateToPeacefulSleep = true }) { SFCategoryItem(title: "Peaceful Sleep", icon: "moon.fill") }
                        Button(action: { navigateToStressRelief = true }) { SFCategoryItem(title: "Stress Relief", icon: "wind") }
                    }
                    .padding(.horizontal)

                    // Stress Assessment Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Stress Assessment")
                            .font(.headline)
                        Text("Answer the following to get your personalized playlist")

                        ProgressView(value: manager.stressPercent)
                            .progressViewStyle(LinearProgressViewStyle(tint: .purple))

                        Text("\(Int(manager.stressPercent * 100))% Stress (\(manager.stressLevel))")
                            .font(.subheadline)
                            .foregroundColor(.gray)

                        NavigationLink(destination: StressSurveyView(
                            onProgressUpdate: { progress in
                                manager.stressPercent = progress
                            },
                            onSurveyComplete: { percent, level in
                                manager.stressPercent = percent
                                manager.stressLevel = level
                            }
                        )) {
                            Text("Questions")
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.purple.opacity(0.8))
                                .foregroundColor(.white)
                                .cornerRadius(16)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(20)
                    .padding(.horizontal)

                    Spacer().frame(height: 100)
                }
                .padding(.top)
            }
            .background(Color(.systemGroupedBackground))
            .navigationDestination(isPresented: $navigateToSleep) { SleepView() }
            .navigationDestination(isPresented: $navigateToMeditation) { MeditationView() }
            .navigationDestination(isPresented: $navigateToFocus) { FocusView() }
            .navigationDestination(isPresented: $navigateToRelax) { RelaxationView() }
            .navigationDestination(isPresented: $navigateToLibrary) { SoundsLibraryView() }
            .navigationDestination(isPresented: $navigateToNature) { NatureView() }
            .navigationDestination(isPresented: $navigateToClassical) { ClassicalView() }
            .navigationDestination(isPresented: $navigateToAmbient) { AmbientView() }
            .navigationDestination(isPresented: $navigateToGuided) { GuidedMeditationView() }
            .navigationDestination(isPresented: $navigateToHappyVibes) { HappyVibesView() }
            .navigationDestination(isPresented: $navigateToDeepFocus) { DeepFocusView() }
            .navigationDestination(isPresented: $navigateToPeacefulSleep) { PeacefulSleepView() }
            .navigationDestination(isPresented: $navigateToProfile) { ProfileView() }
            .navigationDestination(isPresented: $navigateToStressRelief) { StressReliefView() }
        }
        .onAppear {
            print("✅ Dashboard loaded for: \(manager.username)")
        }
    }

    func saveMoodToBackend(_ mood: String) {
        guard let url = URL(string: "http://localhost/lifeapp/savemood.php") else { return }
        let parameters: [String: Any] = ["email_or_number": manager.email, "mood": mood]
        guard let httpBody = try? JSONSerialization.data(withJSONObject: parameters) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = httpBody

        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                print("❌ Error: \(error.localizedDescription)")
                return
            }
            guard let data = data else { return }
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    print("✅ Mood saved: \(json)")
                }
            } catch {
                print("❌ JSON parse error: \(error.localizedDescription)")
            }
        }.resume()
    }
}

// MARK: - Supporting Views (MoodIcon, SFCategoryItem, LibraryItem, LiveNoteView remain unchanged)

// MARK: - Supporting Views

struct MoodIcon: View {
    var title: String
    var icon: String
    var isSelected: Bool
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(isSelected ? .white : .purple)
                Text(title)
                    .font(.caption)
                    .foregroundColor(isSelected ? .white : .black)
            }
            .padding()
            .frame(width: 80, height: 80)
            .background(isSelected ? Color.purple : Color.gray.opacity(0.1))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.purple : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct SFCategoryItem: View {
    var title: String
    var icon: String
    @State private var isHovered = false
    @State private var isPressed = false

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .foregroundColor(.purple)
                .padding(12)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(radius: 2)

            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.black)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.purple.opacity(0.1))
        .cornerRadius(20)
        .scaleEffect(isHovered || isPressed ? 1.08 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isHovered || isPressed)
        .onHover { inside in
            isHovered = inside
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

struct LibraryItem: View {
    var title: String

    var body: some View {
        HStack {
            Label(title, systemImage: "music.note")
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct LiveNoteView: View {
    @State private var currentNote: String = ""
    @State private var currentIcon: String = "sparkles"
    @State private var timer: Timer?

    let notesWithIcons: [(text: String, icon: String)] = [
        ("Take a deep breath and relax.", "lungs"),
        ("Hydrate yourself today!", "drop.fill"),
        ("Stretch your body and mind.", "figure.walk"),
        ("Small breaks lead to big focus.", "timer"),
        ("Your well-being matters.", "heart.fill"),
        ("Unplug to recharge.", "bolt.slash"),
        ("Silence is powerful.", "speaker.slash.fill"),
        ("Today is a fresh start.", "sunrise.fill"),
        ("You’ve got this.", "hand.thumbsup.fill"),
        ("Peace begins with you.", "leaf.fill")
    ]

    var body: some View {
        HStack {
            Text(currentNote)
                .font(.subheadline)
                .foregroundColor(.white)
                .multilineTextAlignment(.leading)
                .padding(.vertical, 4)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
                .id(currentNote)

            Spacer()

            Image(systemName: currentIcon)
                .font(.title2)
                .foregroundColor(.white)
                .padding(.trailing, 8)
                .transition(.scale.combined(with: .opacity))
                .id(currentIcon)
        }
        .onAppear {
            updateNote()
            timer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { _ in
                withAnimation(.easeInOut(duration: 0.6)) {
                    updateNote()
                }
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }

    private func updateNote() {
        if let new = notesWithIcons.randomElement() {
            currentNote = new.text
            currentIcon = new.icon
        }
    }
}

// MARK: - Preview
#Preview {
    DashboardView()
        .environmentObject(NowPlayingManager.shared)
}
