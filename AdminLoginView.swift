import SwiftUI

struct AdminLoginView: View {
    @State private var emailOrNumber: String = ""
    @State private var password: String = ""
    @State private var showDashboard = false

    @State private var showAlert = false
    @State private var alertMessage = ""

    @AppStorage("isAdminLoggedIn") var isAdminLoggedIn: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple.opacity(0.5), Color.purple.opacity(0.7)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 24) {
                    Spacer()

                    Text("Zenlife")
                        .font(.custom("Snell Roundhand", size: 36))
                        .foregroundColor(.black)

                    Image("zendesk_logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 100, height: 100)

                    (
                        Text("Log into your ")
                            .font(.custom("Georgia", size: 18)) +
                        Text("Zenlife")
                            .font(.custom("Snell Roundhand", size: 18))
                            .bold() +
                        Text(" Admin account")
                            .font(.custom("Georgia", size: 18))
                    )
                    .multilineTextAlignment(.center)

                    VStack(spacing: 12) {
                        LoginInputField(icon: "at", placeholder: "Email or Number", text: $emailOrNumber)
                        LoginInputField(icon: "key", placeholder: "Password", text: $password, isSecure: true)
                    }
                    .padding(.horizontal)

                    Button(action: {
                        loginAdmin()
                    }) {
                        Text("Create your life....")
                            .font(.custom("Georgia", size: 16))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white.opacity(0.7))
                            .cornerRadius(16)
                    }
                    .padding(.horizontal)

                    if showAlert {
                        Text(alertMessage)
                            .foregroundColor(.red)
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    Text("By tapping Continue or logging into an existing Calm account, you agree to our Terms and acknowledge that you have read our Privacy Policy.")
                        .font(.custom("Georgia", size: 12))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .padding()

                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationDestination(isPresented: $showDashboard) {
                AddNewTrackView()
                    .navigationBarBackButtonHidden(true)
            }
        }
    }

    func loginAdmin() {
        guard !emailOrNumber.isEmpty, !password.isEmpty else {
            alertMessage = "Please fill in all fields."
            showAlert = true
            return
        }

        guard let url = URL(string:ServiceApi.adminsignin) else {
            alertMessage = "Invalid server URL."
            showAlert = true
            return
        }

        let parameters = [
            "email_or_number": emailOrNumber,
            "password": password
        ]

        let formBody = parameters.map {
            "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        }.joined(separator: "&")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = formBody.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    alertMessage = "Network error: \(error.localizedDescription)"
                    showAlert = true
                }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    alertMessage = "No data received from server."
                    showAlert = true
                }
                return
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let status = json["status"] as? Bool {
                    DispatchQueue.main.async {
                        if status {
                            isAdminLoggedIn = true
                            showDashboard = true
                        } else {
                            alertMessage = json["error"] as? String ?? "Login failed"
                            showAlert = true
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        alertMessage = "Invalid response from server."
                        showAlert = true
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    alertMessage = "Error parsing server response."
                    showAlert = true
                }
            }
        }.resume()
    }
}

// MARK: - Reusable Input Field
struct LoginInputField: View {
    var icon: String
    var placeholder: String
    @Binding var text: String
    var isSecure: Bool = false

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.black)

            if isSecure {
                SecureField(placeholder, text: $text)
                    .font(.custom("Georgia", size: 16))
            } else {
                TextField(placeholder, text: $text)
                    .font(.custom("Georgia", size: 16))
            }
        }
        .padding()
        .background(Color.white.opacity(0.3))
        .cornerRadius(8)
    }
}

// MARK: - Preview
#Preview {
    AdminLoginView()
}
