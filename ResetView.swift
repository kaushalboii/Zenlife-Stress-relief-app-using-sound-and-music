import SwiftUI

struct ZenlifeResetPasswordView: View {
    @State private var firstName = ""
    @State private var emailOrNumber = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""

    @FocusState private var focusedField: Field?

    @State private var showAlert = false
    @State private var alertMessage = ""

    @State private var showVerification = false
    @State private var isVerified = false

    @Environment(\.dismiss) private var dismiss

    enum Field: Hashable {
        case firstName, email, newPassword, confirmPassword
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple.opacity(0.9), Color.purple.opacity(0.7)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        Spacer().frame(height: 44)

                        Text("Zenlife")
                            .font(.custom("Snell Roundhand", size: 32))
                            .bold()

                        (
                            Text("Forgot your ") +
                            Text("Zenlife")
                                .font(.custom("Snell Roundhand", size: 18))
                                .italic() +
                            Text(" account.....")
                        )

                        Group {
                            CustomInputField(icon: "person.fill", placeholder: "First Name", text: $firstName)
                                .focused($focusedField, equals: .firstName)

                            CustomInputField(icon: "envelope.fill", placeholder: "Email or Number", text: $emailOrNumber)
                                .focused($focusedField, equals: .email)

                            CustomInputField(icon: "key.fill", placeholder: "New Password", text: $newPassword, isSecure: true)
                                .focused($focusedField, equals: .newPassword)

                            CustomInputField(icon: "key.fill", placeholder: "Confirm Password", text: $confirmPassword, isSecure: true)
                                .focused($focusedField, equals: .confirmPassword)
                        }

                        // MARK: - Create Life Button
                        Button(action: {
                            if validateFields() {
                                showVerification = true
                            }
                        }) {
                            Text("Create your life....")
                                .fontWeight(.medium)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white.opacity(0.9))
                                .cornerRadius(20)
                        }
                        .sheet(isPresented: $showVerification) {
                            ImageVerificationView(isVerified: $isVerified) { verified in
                                showVerification = false
                                if verified {
                                    resetPassword()
                                } else {
                                    alertMessage = "⚠️ Please confirm your verification."
                                    showAlert = true
                                }
                            }
                        }

                        if showAlert {
                            Text(alertMessage)
                                .foregroundColor(.red)
                                .font(.footnote)
                                .multilineTextAlignment(.center)
                        }

                        Text("By tapping Continue or logging into an existing Zenlife account, you agree to our Terms and acknowledge our Privacy Policy.")
                            .font(.footnote)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        Spacer().frame(height: 40)
                    }
                    .padding()
                    .onTapGesture {
                        focusedField = nil
                    }
                }
            }
            .alert("Password Reset", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
        }
    }

    // MARK: - Validate Fields Before Verification
    func validateFields() -> Bool {
        if firstName.isEmpty {
            alertMessage = "Please enter your First Name."
            showAlert = true
            return false
        }
        if emailOrNumber.isEmpty {
            alertMessage = "Please enter your Email or Number."
            showAlert = true
            return false
        }
        if newPassword.isEmpty {
            alertMessage = "Please enter your new password."
            showAlert = true
            return false
        }
        if newPassword != confirmPassword {
            alertMessage = "Passwords do not match."
            showAlert = true
            return false
        }
        return true
    }

    // MARK: - Reset Password Function
    func resetPassword() {
        guard let url = URL(string: ServiceApi.userresetpassword) else {
            alertMessage = "Invalid URL."
            showAlert = true
            return
        }

        let parameters = [
            "email_or_number": emailOrNumber,
            "password": newPassword
        ]

        let formBody = parameters.map { key, value in
            return "\(key)=\(value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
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
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    let status = json["status"] as? Bool ?? false
                    let message = json["message"] as? String ?? "Unknown response"

                    DispatchQueue.main.async {
                        alertMessage = message
                        showAlert = true
                        if status {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                dismiss()
                            }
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
                    alertMessage = "Failed to parse server response."
                    showAlert = true
                }
            }
        }.resume()
    }
}

// MARK: - Image Verification View
struct ImageVerificationView: View {
    @Binding var isVerified: Bool
    var onComplete: (Bool) -> Void

    @State private var selected: Set<String> = []

    let images = [
        ("cat", "🐱"),
        ("dog", "🐶"),
        ("car", "🚗"),
        ("cat2", "🐈")
    ]

    var correctAnswers: Set<String> = ["cat", "cat2"]

    var body: some View {
        VStack(spacing: 20) {
            Text("Select all cats 🐱")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(images, id: \.0) { image in
                    Button {
                        if selected.contains(image.0) {
                            selected.remove(image.0)
                        } else {
                            selected.insert(image.0)
                        }
                    } label: {
                        Text(image.1)
                            .font(.system(size: 48))
                            .frame(width: 100, height: 100)
                            .background(selected.contains(image.0) ? Color.green.opacity(0.6) : Color.white)
                            .cornerRadius(12)
                            .shadow(radius: 4)
                    }
                }
            }

            HStack {
                Button("Cancel") {
                    onComplete(false)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.3))
                .cornerRadius(12)

                Button("Verify") {
                    let success = selected == correctAnswers
                    isVerified = success
                    onComplete(success)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.purple.opacity(0.8))
                .foregroundColor(.white)
                .cornerRadius(12)
            }
        }
        .padding()
    }
}

// MARK: - Preview
#Preview {
    ZenlifeResetPasswordView()
}
