import SwiftUI

struct SignOutView: View {
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = true
    @AppStorage("loginSource") var loginSource: String = ""
    @AppStorage("isAdminLoggedIn") var isAdminLoggedIn: Bool = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.purple.opacity(0.1))
                    .frame(width: 120, height: 120)
                Image(systemName: "music.note")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 50, height: 50)
                    .foregroundColor(.purple)
            }

            Text("Ready to Leave?")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.black)

            Text("We'll miss you! Remember, taking\nbreaks is part of self-care.")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)

            Spacer()

            Button {
                // ✅ Stop any playing audio
                NowPlayingManager.shared.stopPlayback()

                // ✅ Clear login state
                if loginSource == "login" || loginSource == "register" {
                    isLoggedIn = false
                } else if isAdminLoggedIn {
                    isAdminLoggedIn = false
                }
                loginSource = ""

                // ✅ Close this view
                dismiss()
            } label: {
                Text("Sign Out")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.purple)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.horizontal)

            Button {
                dismiss()
            } label: {
                Text("Cancel")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .foregroundColor(.purple)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.purple, lineWidth: 1)
                    )
            }
            .padding(.horizontal)

            Text("You can always come back to find your peace")
                .font(.footnote)
                .foregroundColor(.gray)
                .padding(.top, 8)

            Spacer()
        }
        .padding()
        .background(Color.white.ignoresSafeArea())
    }
}

struct SignOutView_Previews: PreviewProvider {
    static var previews: some View {
        SignOutView()
    }
}
