import SwiftUI

struct ZenlifeLoginView: View {
    @State private var emailOrNumber: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String = ""
    @State private var showAlert: Bool = false
    @State private var navigateToAdmin = false
    @State private var navigateToRegister = false
    @State private var navigateToNeeds = false

    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    @AppStorage("loginSource") var loginSource: String = "" // "login" or "register"

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple.opacity(0.9), Color.purple.opacity(0.7)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 20) {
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

                    Text("Log into your *Zenlife* account")
                        .font(.system(size: 18, weight: .medium, design: .serif))
                        .multilineTextAlignment(.center)
                        .foregroundColor(.black)

                    HStack {
                        Image(systemName: "envelope.fill")
                            .foregroundColor(.black)
                        TextField("Email or Number", text: $emailOrNumber)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    .padding()
                    .background(Color.white.opacity(0.4))
                    .cornerRadius(10)
                    .padding(.horizontal)

                    HStack {
                        Image(systemName: "key.fill")
                            .foregroundColor(.black)
                        SecureField("Password", text: $password)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                    }
                    .padding()
                    .background(Color.white.opacity(0.4))
                    .cornerRadius(10)
                    .padding(.horizontal)

                    Button(action: {
                        loginUser()
                    }) {
                        Text("Login")
                            .foregroundColor(.black)
                            .padding()
                            .frame(maxWidth: 200)
                            .background(Color.white.opacity(0.4))
                            .cornerRadius(20)
                    }

                    Text("or")
                        .foregroundColor(.black)

                    Button(action: {
                        navigateToAdmin = true
                    }) {
                        HStack(spacing: 5) {
                            Image(systemName: "person.fill")
                            Text("Admin account")
                        }
                        .foregroundColor(.black)
                        .font(.footnote)
                    }

                    Text("""
                    By tapping Continue or logging into an existing Zenlife account, you agree to our Terms and acknowledge that you have read our Privacy Policy.
                    """)
                    .font(.footnote)
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 25)

                    Button(action: {
                        navigateToRegister = true
                    }) {
                        Text("Need an account? Sign up")
                            .foregroundColor(.black)
                            .font(.footnote)
                            .underline()
                    }

                    Spacer()
                }
                .padding(.top, 40)
            }
            .navigationDestination(isPresented: $navigateToAdmin) {
                AdminLoginView()
            }
            .navigationDestination(isPresented: $navigateToRegister) {
                ZenlifeRegisterView()
            }
            .navigationDestination(isPresented: $navigateToNeeds) {
                NeedsSelectionView()
            }
            // Alert for login failure
            .alert("Login Failed", isPresented: $showAlert, actions: {
                Button("OK", role: .cancel) { }
            }, message: {
                Text(errorMessage)
            })
        }
    }

    // MARK: - Login Function
    func loginUser() {
        guard let url = URL(string: ServiceApi.Userlogin) else {
            self.errorMessage = "Invalid server URL"
            self.showAlert = true
            return
        }

        let parameters: [String: Any] = [
            "email_or_number": emailOrNumber,
            "password": password
        ]

        guard let httpBody = try? JSONSerialization.data(withJSONObject: parameters, options: []) else {
            self.errorMessage = "Error encoding request"
            self.showAlert = true
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = httpBody

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Request error: \(error.localizedDescription)"
                    self.showAlert = true
                }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    self.errorMessage = "No data received"
                    self.showAlert = true
                }
                return
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if let status = json["status"] as? Bool, status == true {
                        DispatchQueue.main.async {
                            Manager.shared.setUserInfo(from: json)

                            if let username = json["name"] as? String {
                                UserDefaults.standard.set(username, forKey: "username")
                                Manager.shared.username = username
                            }

                            self.isLoggedIn = true
                            self.loginSource = "login"
                            self.navigateToNeeds = true
                        }
                    } else {
                        DispatchQueue.main.async {
                            self.errorMessage = json["message"] as? String ?? "Login failed"
                            self.showAlert = true
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        self.errorMessage = "Unexpected server response"
                        self.showAlert = true
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = "JSON parsing error: \(error.localizedDescription)"
                    self.showAlert = true
                }
            }
        }.resume()
    }
}

struct ZenlifeLoginView_Previews: PreviewProvider {
    static var previews: some View {
        ZenlifeLoginView()
    }
}
