import SwiftUI
import UniformTypeIdentifiers
import AVFoundation

struct AddNewTrackView: View {
    @State private var trackName: String = ""
    @State private var selectedCategory: String = "nature"
    @State private var showImagePicker = false
    @State private var showAudioPicker = false
    @State private var selectedImage: UIImage?
    @State private var selectedAudioURL: URL?
    @State private var uploadStatus: String?

    @AppStorage("isAdminLoggedIn") var isAdminLoggedIn: Bool = true

    let categories = [
        "ambient","classical","focus","guided","HappyVibes","meditation","nature",
        "sleep","Relaxation","Stress Relief","deepfocus","peacefulsleep"
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    // Upload Image
                    Button(action: { showImagePicker.toggle() }) {
                        ZStack {
                            Circle()
                                .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [6]))
                                .foregroundColor(Color.purple.opacity(0.3))
                                .frame(width: 150, height: 150)

                            VStack {
                                if let image = selectedImage {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 100, height: 100)
                                        .clipShape(Circle())
                                } else {
                                    Image(systemName: "icloud.and.arrow.up")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 40, height: 40)
                                        .foregroundColor(.purple)
                                }

                                Text(selectedImage == nil ? "Upload Image" : "Image Selected")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text("JPG/PNG up to 5MB")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                        }
                    }

                    // Upload Audio
                    Button(action: { showAudioPicker.toggle() }) {
                        ZStack {
                            Circle()
                                .fill(Color.purple.opacity(0.1))
                                .frame(width: 150, height: 150)

                            VStack {
                                Image(systemName: "music.note")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 30, height: 30)
                                    .foregroundColor(.purple)

                                Text(selectedAudioURL == nil ? "Upload Track" : "Track Selected")
                                    .font(.caption)
                                    .foregroundColor(.purple)

                                Text("Select audio file")
                                Text("Limit 5MB")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                        }
                    }

                    // Track Name Field
                    TextField("Enter track name", text: $trackName)
                        .padding()
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(10)
                        .padding(.horizontal)

                    // Category Picker
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Playlist Name")
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .padding(.leading)

                        Picker("Select category", selection: $selectedCategory) {
                            ForEach(categories, id: \.self) { category in
                                Text(category).tag(category)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .padding()
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(10)
                        .padding(.horizontal)
                    }

                    // Upload Button
                    Button(action: uploadTrack) {
                        Text("Add Track")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.purple)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)

                    // Upload Status
                    if let status = uploadStatus {
                        Text(status)
                            .foregroundColor(.gray)
                            .padding()
                    }

                    // Logout
                    Button("Logout") {
                        isAdminLoggedIn = false
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.purple, lineWidth: 1)
                    )
                    .padding(.horizontal)
                }
                .padding(.top)
                .navigationTitle("Add New Track")
                .navigationBarTitleDisplayMode(.inline)
            }
            .onTapGesture { hideKeyboard() } // dismiss keyboard
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(image: $selectedImage)
        }
        .sheet(isPresented: $showAudioPicker) {
            DocumentPicker(url: $selectedAudioURL)
        }
    }

    // MARK: - Upload Logic
    func uploadTrack() {
        guard let image = selectedImage,
              let audioURL = selectedAudioURL,
              let imageData = image.jpegData(compressionQuality: 0.8) else {
            uploadStatus = "Select both image and audio"
            return
        }

        // ✅ Size check (5MB max)
        if let fileSize = try? FileManager.default.attributesOfItem(atPath: audioURL.path)[.size] as? Int,
           fileSize > 5_000_000 {
            uploadStatus = "Audio file too large (max 5MB)"
            return
        }

        let boundary = UUID().uuidString
        var request = URLRequest(url: URL(string: ServiceApi.upload)!)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // song_name
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"song_name\"\r\n\r\n")
        body.append("\(trackName)\r\n")

        // playlist_name
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"playlist_name\"\r\n\r\n")
        body.append("\(selectedCategory)\r\n")

        // image
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"track.jpg\"\r\n")
        body.append("Content-Type: image/jpeg\r\n\r\n")
        body.append(imageData)
        body.append("\r\n")

        // audio (as music)
        if let audioData = try? Data(contentsOf: audioURL) {
            let filename = audioURL.lastPathComponent
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"music\"; filename=\"\(filename)\"\r\n")
            body.append("Content-Type: audio/mpeg\r\n\r\n")
            body.append(audioData)
            body.append("\r\n")
        }

        body.append("--\(boundary)--\r\n")
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    uploadStatus = "Error: \(error.localizedDescription)"
                } else if let data = data, let responseText = String(data: data, encoding: .utf8) {
                    uploadStatus = "Upload complete: \(responseText)"
                    // ✅ Reset form
                    trackName = ""
                    selectedImage = nil
                    selectedAudioURL = nil
                }
            }
        }.resume()
    }
}

// MARK: - Image Picker
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker
        init(_ parent: ImagePicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            picker.dismiss(animated: true)
            parent.image = info[.originalImage] as? UIImage
        }
    }

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
}

// MARK: - Audio Picker
struct DocumentPicker: UIViewControllerRepresentable {
    @Binding var url: URL?

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let parent: DocumentPicker
        init(_ parent: DocumentPicker) { self.parent = parent }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            parent.url = urls.first
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            controller.dismiss(animated: true)
        }
    }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.audio])
        picker.delegate = context.coordinator
        picker.allowsMultipleSelection = false
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
}

// MARK: - Helpers
fileprivate extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                        to: nil, from: nil, for: nil)
    }
}

struct AddNewTrackView_Previews: PreviewProvider {
    static var previews: some View {
        AddNewTrackView()
    }
}
