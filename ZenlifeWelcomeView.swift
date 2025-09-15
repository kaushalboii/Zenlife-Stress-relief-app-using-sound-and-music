import SwiftUI

struct ZenlifeWelcomeView: View {
    @State private var navigateToRegister = false
    @State private var navigateToLogin = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(gradient: Gradient(colors: [Color.purple.opacity(0.9), Color.purple.opacity(0.7)]),
                               startPoint: .top,
                               endPoint: .bottom)
                    .ignoresSafeArea()

                VStack(spacing: 30) {
                    Spacer()

                    VStack(spacing: 10) {
                        Text("Zenlife")
                            .font(.custom("Snell Roundhand", size: 40))
                            .foregroundColor(.black)

                        Image("zendesk_logo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)
                    }

                    Text("Keep your calm journey going")
                        .font(.title3)
                        .foregroundColor(.black)

                    Button(action: {
                        navigateToRegister = true
                    }) {
                        HStack {
                            Image(systemName: "phone.fill")
                                .foregroundColor(.black)
                            Text("Continue with Number")
                                .foregroundColor(.black)
                                .font(.system(size: 16, weight: .medium, design: .serif))
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.white.opacity(0.4))
                        .cornerRadius(20)
                        .padding(.horizontal, 40)
                    }

                    Text("""
                    By tapping Continue or logging into an existing Calm account, you agree to our Terms and acknowledge that you have read our Privacy Policy, which explains how to opt out of offers and promos
                    """)
                        .font(.footnote)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 25)

                    // ✅ Login link
                    Button(action: {
                        navigateToLogin = true
                    }) {
                        Text("Have an account? Log in")
                            .foregroundColor(.black)
                            .font(.footnote)
                            .underline()
                    }

                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationBarBackButtonHidden(false)
            .navigationDestination(isPresented: $navigateToRegister) {
                ZenlifeRegisterView()
            }
            .navigationDestination(isPresented: $navigateToLogin) {
                ZenlifeLoginView()
            }
        }
    }
}

#Preview {
    ZenlifeWelcomeView()
}
