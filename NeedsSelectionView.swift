import SwiftUI

struct NeedsSelectionView: View {
    var hideBackButton: Bool = false // 👈 Added to control back button visibility

    @State private var selectedOptions: Set<String> = []
    @State private var navigateToDashboardTab = false

    let options: [(icon: String, label: String)] = [
        ("leaf", "Develop Gratitude"),
        ("moon", "Restful Nights"),
        ("gear", "Reduce Stress"),
        ("wind", "Calm Your Mind"),
        ("person.crop.circle.badge.checkmark", "Strengthen Confidence"),
        ("chart.line.uptrend.xyaxis", "Improve Performance"),
        ("face.smiling", "Lift Your Mood")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.9), Color.purple.opacity(0.7)]),
                               startPoint: .top,
                               endPoint: .bottom)
                    .ignoresSafeArea()

                VStack(spacing: 25) {
                    VStack(spacing: 8) {
                        Text("From Stress to Serenity–")
                            .font(.title3)
                            .fontWeight(.regular) +
                        Text("Zenlife...")
                            .font(.title3)
                            .italic()

                        Text("We’ll sort your needs based on your ")
                            .font(.subheadline)
                            .fontWeight(.regular) +
                        Text("life...")
                            .font(.subheadline)
                            .italic()
                    }
                    .foregroundColor(.black)
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal)

                    VStack(spacing: 12) {
                        ForEach(options, id: \.label) { option in
                            SelectableOption(icon: option.icon,
                                             label: option.label,
                                             isSelected: selectedOptions.contains(option.label)) {
                                if selectedOptions.contains(option.label) {
                                    selectedOptions.remove(option.label)
                                } else {
                                    selectedOptions.insert(option.label)
                                }
                            }
                        }
                    }

                    Spacer()

                    Button(action: {
                        print("Selected options: \(selectedOptions)")
                        navigateToDashboardTab = true
                    }) {
                        Text("Continue")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white.opacity(0.3))
                            .foregroundColor(.black)
                            .cornerRadius(15)
                            .padding(.horizontal)
                    }
                    .padding(.bottom)
                }
                .padding(.top, 40)
            }
            .navigationBarBackButtonHidden(hideBackButton) // 👈 Hides back button when needed
            .fullScreenCover(isPresented: $navigateToDashboardTab) {
                DashboardView()
            }
        }
    }
}

struct SelectableOption: View {
    var icon: String
    var label: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(label)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.white.opacity(0.5) : Color.purple.opacity(0.6))
            .foregroundColor(.black)
            .font(.system(size: 16, weight: .semibold, design: .serif))
            .cornerRadius(25)
            .padding(.horizontal)
        }
    }
}

// MARK: - Preview
#Preview {
    NeedsSelectionView(hideBackButton: false) // 👈 Back button visible in preview
}
