import SwiftUI

struct PrivacySettingsView: View {
    @ObservedObject var manager = Manager.shared
    @AppStorage("isLoggedIn") var isLoggedIn: Bool = true

    @State private var showConfirmation = false
    @State private var showImagePicker = false
    @State private var profileName: String = ""
    @State private var profileImage: UIImage? = nil

    // ✅ Toast State
    @State private var showToast = false
    @State private var toastMessage = ""
    @State private var toastColor: Color = .green

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {

                    // MARK: - Profile Picture
                    VStack(spacing: 12) {
                        if let image = profileImage {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 120, height: 120)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.purple.opacity(0.5), lineWidth: 2))
                                .shadow(radius: 4)
                                .onTapGesture { showImagePicker = true }
                        } else if let url = URL(string: manager.profileImageURL), !manager.profileImageURL.isEmpty {
                            AsyncImage(url: url) { image in
                                image.resizable().aspectRatio(contentMode: .fill)
                            } placeholder: {
                                ProgressView()
                            }
                            .frame(width: 120, height: 120)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.purple.opacity(0.5), lineWidth: 2))
                            .shadow(radius: 4)
                            .onTapGesture { showImagePicker = true }
                        } else {
                            Image(systemName: "person.circle.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 120, height: 120)
                                .foregroundColor(.purple.opacity(0.4))
                                .clipShape(Circle())
                                .onTapGesture { showImagePicker = true }
                        }

                        Text("Tap to change photo")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 32)

                    // MARK: - Name Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Display Name")
                            .font(.headline)
                            .padding(.horizontal)

                        TextField("Enter your name", text: $profileName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .padding(.horizontal)
                    }

                    // MARK: - Save Button
                    Button(action: saveProfileChanges) {
                        Label("Save Changes", systemImage: "checkmark.circle")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.purple)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)

                    Divider()
                        .padding(.vertical)

                    // MARK: - Delete Account Section
                    VStack(spacing: 12) {
                        Text("Delete Account")
                            .font(.headline)
                            .foregroundColor(.red)

                        Text("This action will permanently delete your account and cannot be undone.")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        Button(role: .destructive) {
                            showConfirmation = true
                        } label: {
                            Label("Delete My Account", systemImage: "trash")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }

                    Divider()
                        .padding(.vertical)

                    // MARK: - Forgot Password Section
                    VStack(spacing: 12) {
                        Text("Forgot Password")
                            .font(.headline)
                            .foregroundColor(.purple)

                        Text("Reset your account password securely.")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        NavigationLink(destination: ZenlifeResetPasswordView()) {
                            Label("Forgot Password", systemImage: "key.fill")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)

                        // 🔗 Privacy Policy moved here
                        Button {
                            if let url = URL(string:  ServiceApi.privacy) {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            Label("Privacy Policy", systemImage: "lock.shield")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.purple)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }

                    Spacer(minLength: 40)
                }
                .padding()
                .navigationTitle("Privacy Settings")
                .onAppear {
                    self.profileName = manager.username
                }
            }
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $profileImage, onImagePicked: uploadProfileImage)
        }
        .alert("Confirm Deletion", isPresented: $showConfirmation) {
            Button("Delete", role: .destructive) {
                deleteAccount()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
        // ✅ Toast Overlay
        .overlay(
            VStack {
                if showToast {
                    Text(toastMessage)
                        .font(.subheadline)
                        .padding()
                        .background(toastColor.opacity(0.9))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                withAnimation {
                                    showToast = false
                                }
                            }
                        }
                }
                Spacer()
            }
            .padding(.top, 40),
            alignment: .top
        )
    }

    // MARK: - Save Name
    func saveProfileChanges() {
        guard !profileName.trimmingCharacters(in: .whitespaces).isEmpty else {
            DispatchQueue.main.async {
                toastMessage = "❌ Name cannot be empty."
                toastColor = .red
                showToast = true
            }
            return
        }

        guard let url = URL(string: ServiceApi.usernameedit) else {
            DispatchQueue.main.async {
                toastMessage = "❌ Invalid server URL."
                toastColor = .red
                showToast = true
            }
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let bodyString = "email_or_number=\(manager.email)&name=\(profileName)"
        request.httpBody = bodyString.data(using: .utf8)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    toastMessage = "❌ Network error: \(error.localizedDescription)"
                    toastColor = .red
                    showToast = true
                }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    toastMessage = "❌ No response from server."
                    toastColor = .red
                    showToast = true
                }
                return
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if let name = json["name"] as? String {
                        DispatchQueue.main.async {
                            manager.username = name
                            profileName = name
                            toastMessage = "✅ Changes saved successfully."
                            toastColor = .green
                            showToast = true
                        }
                    } else if let error = json["error"] as? String {
                        DispatchQueue.main.async {
                            toastMessage = "❌ \(error)"
                            toastColor = .red
                            showToast = true
                        }
                    } else {
                        DispatchQueue.main.async {
                            toastMessage = "❌ Unexpected response format."
                            toastColor = .red
                            showToast = true
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    toastMessage = "❌ JSON parsing error: \(error.localizedDescription)"
                    toastColor = .red
                    showToast = true
                }
            }
        }.resume()
    }

    // MARK: - Upload Image
    func uploadProfileImage(_ image: UIImage) {
        guard let imageData = image.jpegData(compressionQuality: 0.8),
              let url = URL(string: ServiceApi.uploadprofileimage) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"email_or_number\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(manager.email)\r\n".data(using: .utf8)!)

        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"profile_image\"; filename=\"profile.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, _, _ in
            if let data = data,
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let imageName = json["profile_image"] as? String {
                DispatchQueue.main.async {
                    manager.profileImageURL = "\(ServiceApi.baseURL)/uploads/profile_images/\(imageName)"
                    toastMessage = "✅ Profile image updated."
                    toastColor = .green
                    showToast = true
                }
            } else {
                DispatchQueue.main.async {
                    toastMessage = "❌ Failed to upload image."
                    toastColor = .red
                    showToast = true
                }
            }
        }.resume()
    }

    // MARK: - Delete Account
    func deleteAccount() {
        guard let url = URL(string: ServiceApi.deleteaccount) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let body = "email_or_number=\(manager.email)"
        request.httpBody = body.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        URLSession.shared.dataTask(with: request) { data, _, _ in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                DispatchQueue.main.async {
                    toastMessage = "❌ Failed to delete account."
                    toastColor = .red
                    showToast = true
                }
                return
            }

            if let success = json["success"] as? Bool, success {
                DispatchQueue.main.async {
                    manager.reset()
                    isLoggedIn = false
                    toastMessage = "✅ Account deleted successfully."
                    toastColor = .green
                    showToast = true
                }
            } else {
                DispatchQueue.main.async {
                    toastMessage = "❌ Delete failed."
                    toastColor = .red
                    showToast = true
                }
            }
        }.resume()
    }

    // MARK: - Image Picker
    struct ImagePicker: UIViewControllerRepresentable {
        @Binding var image: UIImage?
        var onImagePicked: (UIImage) -> Void

        func makeCoordinator() -> Coordinator {
            Coordinator(self)
        }

        class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
            let parent: ImagePicker

            init(_ parent: ImagePicker) {
                self.parent = parent
            }

            func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
                picker.dismiss(animated: true)
                if let uiImage = info[.originalImage] as? UIImage {
                    parent.image = uiImage
                    parent.onImagePicked(uiImage)
                }
            }
        }

        func makeUIViewController(context: Context) -> UIImagePickerController {
            let picker = UIImagePickerController()
            picker.delegate = context.coordinator
            return picker
        }

        func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    }
}

// MARK: - Preview
struct PrivacySettingsView_Previews: PreviewProvider {
    static var previews: some View {
        PrivacySettingsView()
    }
}
