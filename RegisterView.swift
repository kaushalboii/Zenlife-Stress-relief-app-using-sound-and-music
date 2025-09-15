import SwiftUI

struct ZenlifeRegisterView: View {
    @State private var name = ""
    @State private var emailOrNumber = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    @FocusState private var focusedField: Field?
    @State private var navigateToNeedsSelection = false
    @State private var navigateToLogin = false
    @State private var showAlert = false
    @State private var alertMessage = ""

    @AppStorage("isLoggedIn") var isLoggedIn: Bool = false
    @AppStorage("loginSource") var loginSource: String = ""

    enum Field: Hashable {
        case name, email, password, confirmPassword
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    LinearGradient(
                        gradient: Gradient(colors: [Color.purple.opacity(0.9), Color.purple.opacity(0.7)]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()

                    ScrollView {
                        VStack(spacing: 20) {
                            Spacer().frame(height: 20)

                            VStack(spacing: 8) {
                                Text("Zenlife")
                                    .font(.custom("Snell Roundhand", size: 32))
                                    .bold()
                            }

                            Text("Create your ")
                                .font(.body) +
                            Text("Zenlife")
                                .font(.custom("Snell Roundhand", size: 18))
                                .italic() +
                            Text(" account to save")
                                .font(.body)

                            Group {
                                // Name input with alert validation
                                CustomInputField(icon: "person.fill", placeholder: "Name", text: $name)
                                    .focused($focusedField, equals: .name)
                                    .onChange(of: name) { oldValue, newValue in
                                        validateName(newValue)
                                    }
                                CustomInputField(icon: "envelope.fill", placeholder: "Email or Number", text: $emailOrNumber)
                                    .focused($focusedField, equals: .email)

                                CustomInputField(icon: "key.fill", placeholder: "Password", text: $password, isSecure: true)
                                    .focused($focusedField, equals: .password)

                                CustomInputField(icon: "key.fill", placeholder: "Confirm Password", text: $confirmPassword, isSecure: true)
                                    .focused($focusedField, equals: .confirmPassword)
                            }

                            Button(action: {
                                registerUser()
                            }) {
                                Text("Create your life....")
                                    .fontWeight(.medium)
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.white.opacity(0.9))
                                    .cornerRadius(20)
                            }
                            .padding(.top, 10)

                            Text("or")
                                .padding(.vertical, 10)

                            Text("By tapping Continue or logging into an existing Zenlife account, you agree to our Terms and acknowledge that you have read our Privacy Policy.")
                                .font(.footnote)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)

                            Button(action: {
                                navigateToLogin = true
                            }) {
                                Text("Have an account? Log in")
                                    .foregroundColor(.black)
                                    .font(.footnote)
                                    .underline()
                            }

                            Spacer().frame(height: 30)
                        }
                        .padding()
                        .frame(minHeight: geometry.size.height)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .onTapGesture {
                        focusedField = nil
                    }
                    .navigationDestination(isPresented: $navigateToNeedsSelection) {
                        NeedsSelectionView(hideBackButton: true)
                    }
                    .navigationDestination(isPresented: $navigateToLogin) {
                        ZenlifeLoginView()
                    }
                    .alert(isPresented: $showAlert) {
                        Alert(title: Text("Registration Failed"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
                    }
                }
            }
        }
    }

    // MARK: - Name Validation
    private func validateName(_ value: String) {
        let filtered = value.filter { $0.isLetter || $0.isWhitespace }
        if filtered != value {
            name = filtered
            alertMessage = "Name can contain only letters and spaces."
            showAlert = true
        }
    }

    // MARK: - Register User Function
    func registerUser() {
        guard !name.isEmpty, !emailOrNumber.isEmpty, !password.isEmpty, !confirmPassword.isEmpty else {
            alertMessage = "All fields are required."
            showAlert = true
            return
        }

        guard password.count >= 8 else {
            alertMessage = "Password must be at least 8 characters long."
            showAlert = true
            return
        }

        guard password == confirmPassword else {
            alertMessage = "Passwords do not match."
            showAlert = true
            return
        }

        guard let url = URL(string: ServiceApi.userregister) else {
            alertMessage = "Invalid server URL."
            showAlert = true
            return
        }

        let body = "name=\(name)&email_or_number=\(emailOrNumber)&password=\(password)"
            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = body.data(using: .utf8)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    alertMessage = "Error: \(error.localizedDescription)"
                    showAlert = true
                }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    alertMessage = "No response from server."
                    showAlert = true
                }
                return
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    print("Register Response: \(json)")
                    if let status = json["status"] as? Bool, status == true {
                        DispatchQueue.main.async {
                            isLoggedIn = true
                            loginSource = "register"
                            navigateToNeedsSelection = true
                            Manager.shared.username = name
                            Manager.shared.email = emailOrNumber
                        }
                    } else {
                        DispatchQueue.main.async {
                            alertMessage = (json["error"] as? String) ?? "Registration failed."
                            showAlert = true
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    alertMessage = "Failed to parse response."
                    showAlert = true
                }
            }
        }.resume()
    }
}

struct CustomInputField: View {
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
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            } else {
                TextField(placeholder, text: $text)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
        }
        .padding()
        .background(Color.white.opacity(0.7))
        .cornerRadius(6)
        .foregroundColor(.black)
        .font(.custom("Georgia", size: 16))
    }
}

struct ZenlifeRegisterView_Previews: PreviewProvider {
    static var previews: some View {
        ZenlifeRegisterView()
    }
}
    
