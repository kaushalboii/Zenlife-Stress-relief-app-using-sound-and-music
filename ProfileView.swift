import SwiftUI

// MARK: - Main Profile View
struct ProfileView: View {
    @ObservedObject var manager = Manager.shared
    @State private var showSignOutScreen = false
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = true

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {

                // MARK: - Profile Picture + Navigation
                NavigationLink(destination: PrivacySettingsView()) {
                    ZStack(alignment: .bottomTrailing) {
                        if let url = URL(string: manager.profileImageURL), !manager.profileImageURL.isEmpty {
                            AsyncImage(url: url) { image in
                                image.resizable().scaledToFill()
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 100, height: 100)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white, lineWidth: 4))
                            .shadow(radius: 6)
                        } else {
                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .padding(20)
                                .frame(width: 100, height: 100)
                                .foregroundColor(.purple)
                                .background(Color.white)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.white, lineWidth: 4))
                                .shadow(radius: 6)
                        }

                        Image(systemName: "camera.fill")
                            .foregroundColor(.white)
                            .padding(8)
                            .background(Color.purple)
                            .clipShape(Circle())
                            .shadow(radius: 3)
                            .padding(.trailing, -10)
                            .padding(.bottom, -10)
                    }
                    .padding(.top, 32)
                }
                .buttonStyle(PlainButtonStyle())

                // MARK: - Username & Email
                Text(manager.username)
                    .font(.title2)
                    .fontWeight(.semibold)

                Text(manager.email)
                    .font(.subheadline)
                    .foregroundColor(.gray)

                // MARK: - Wellness Progress
                VStack(alignment: .leading, spacing: 16) {
                    Text("Your Wellness Journey")
                        .font(.headline)

                    ZStack {
                        Circle()
                            .stroke(Color.purple.opacity(0.2), lineWidth: 20)

                        Circle()
                            .trim(from: 0, to: CGFloat(manager.stressPercent))
                            .stroke(Color.purple, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .animation(.easeOut(duration: 1.0), value: manager.stressPercent)

                        VStack(spacing: 2) {
                            Text("\(Int(manager.stressPercent * 100))%")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.purple)
                            Text(manager.stressLevel)
                                .font(.subheadline)
                                .foregroundColor(.purple)
                        }
                    }
                    .frame(width: 180, height: 150)
                }

                // MARK: - Music Therapy
                VStack(alignment: .leading, spacing: 10) {
                    Text("Your Music Therapy")
                        .font(.headline)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            TherapyNavLinks()
                        }
                    }
                }
                .padding(.horizontal)

                // MARK: - Settings
                VStack(spacing: 1) {
                    Text("Settings")
                        .font(.headline)
                        .padding(.top)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    NavigationLink(destination: PrivacySettingsView()) {
                        SettingsItem(title: "Privacy Settings", systemImage: "lock")
                    }

                    NavigationLink(destination: TermsOfServiceView()) {
                        SettingsItem(title: "Terms of Service", systemImage: "doc.plaintext")
                    }

                    Button {
                        showSignOutScreen = true
                    } label: {
                        HStack {
                            Image(systemName: "arrow.backward.square")
                                .foregroundColor(.purple)
                            Text("Sign Out")
                                .font(.subheadline)
                                .foregroundColor(.black)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .background(Color.white)
                    }
                }
                .padding(.horizontal)

                Spacer(minLength: 40)
            }
        }
        .sheet(isPresented: $showSignOutScreen) {
            SignOutView()
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.light)
    }
}

// MARK: - Therapy Navigation Links
struct TherapyNavLinks: View {
    var body: some View {
        Group {
            NavigationLink(destination: NatureView()) { TherapyItem(icon: "leaf", title: "Nature") }
            NavigationLink(destination: ClassicalView()) { TherapyItem(icon: "music.note", title: "Classical") }
            NavigationLink(destination: AmbientView()) { TherapyItem(icon: "wind", title: "Ambient") }
            NavigationLink(destination: DeepFocusView()) { TherapyItem(icon: "brain.head.profile", title: "Deep Focus") }
            NavigationLink(destination: FocusView()) { TherapyItem(icon: "eye", title: "Focus") }
            NavigationLink(destination: GuidedMeditationView()) { TherapyItem(icon: "person.crop.circle.badge.plus", title: "Guided Meditation") }
            NavigationLink(destination: HappyVibesView()) { TherapyItem(icon: "sun.max", title: "Happy Vibes") }
            NavigationLink(destination: MeditationView()) { TherapyItem(icon: "waveform.path.ecg", title: "Meditation") }
            NavigationLink(destination: PeacefulSleepView()) { TherapyItem(icon: "cloud.moon", title: "Peaceful Sleep") }
            NavigationLink(destination: RelaxationView()) { TherapyItem(icon: "wind", title: "Relaxation") }
            NavigationLink(destination: SleepView()) { TherapyItem(icon: "moon.zzz", title: "Sleep") }
            NavigationLink(destination: StressReliefView()) { TherapyItem(icon: "face.smiling", title: "Stress Relief") }
        }
    }
}

// MARK: - Reusable Components
struct TherapyItem: View {
    var icon: String
    var title: String

    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.purple)
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding()
        .frame(width: 120)
        .background(Color.purple.opacity(0.1))
        .cornerRadius(16)
    }
}

struct SettingsItem: View {
    var title: String
    var systemImage: String

    var body: some View {
        HStack {
            Image(systemName: systemImage)
                .foregroundColor(.purple)
            Text(title)
                .font(.subheadline)
                .foregroundColor(.black)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
    }
}

// MARK: - Terms of Service View
struct TermsOfServiceView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Terms of Service")
                    .font(.title)
                    .fontWeight(.bold)

                Group {
                    Text("1. Acceptance of Terms").font(.headline)
                    Text("By downloading, accessing, or using the app, you agree to be bound by these terms. If you do not agree, please do not use the app.")

                    Text("2. User Accounts").font(.headline)
                    Text("You must be at least 13 years old to use this app. You are responsible for maintaining the security of your login credentials. You agree to provide accurate and up-to-date information during registration.")

                    Text("3. Use of the App").font(.headline)
                    Text("The app is for personal, non-commercial use only. You agree not to misuse the app, including: Attempting to reverse engineer, hack, or disrupt our services. Posting or sharing harmful, abusive, or offensive content.")

                    Text("4. Content & Intellectual Property").font(.headline)
                    Text("All content (audio, UI, design, text) is owned by [Your Company Name] or licensed to us. You may not reproduce, modify, or distribute any content without permission.")

                    Text("5. Privacy").font(.headline)
                    Text("Your privacy is important to us. Please review our Privacy Policy to understand how we collect, use, and protect your information.")

                    Text("6. Subscriptions & Payments").font(.headline)
                    Text("Some features may require a subscription or in-app purchases. All payments are handled through the App Store / Google Play and are subject to their terms.")

                    Text("7. Disclaimer").font(.headline)
                    Text("We make no guarantees regarding the effectiveness of any meditation, mood tracking, or wellness content. This app is not a substitute for professional medical advice or therapy.")

                    Text("8. Termination").font(.headline)
                    Text("We reserve the right to terminate or suspend your access if you violate these terms.")

                    Text("9. Changes to Terms").font(.headline)
                    Text("We may update these terms from time to time. You will be notified of significant changes.")

                    Text("10. Contact").font(.headline)
                    Text("📧 zenlife.app@gmail.com\n📍 [SIMATS]")
                }
            }
            .padding()
        }
        .navigationTitle("Terms of Service")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview
struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ProfileView()
        }
        .preferredColorScheme(.light)
    }
}
