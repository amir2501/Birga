//
//  CreateEventView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/12/25.
//
//
//  CreateEventView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/12/25.
//

import SwiftUI
import PhotosUI

struct CreateEventView: View {
    @Environment(\.dismiss) var dismiss
    @State private var isEmergency = false
    @State private var title = ""
    @State private var amount = ""
    @State private var description = ""
    @State private var showAlert = false

    let emergencyImages = [
        "emergancy1-Fire.jpeg",
        "emergancy2-hospital.jpeg",
        "emergancy3-floating.jpeg",
        "emergancy4-earthquake.jpeg",
        "emergancy5-Volcano.jpeg",
        "emergancy6-tornado.jpeg"
    ]

    let regularImages = [
        "birthday.jpg",
        "brithday2.jpeg",
        "food-donation.jpeg",
        "dinning.jpeg",
        "corporative.jpeg",
        "party1.jpeg",
        "party2.jpeg"
    ]

    @State private var selectedImage: String = "birthday.jpg"
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var selectedUIImage: UIImage?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                GroupBox(label: Text("Event Details").font(.headline)) {
                    Toggle("Emergency", isOn: $isEmergency)
                        .padding(.bottom)
                        .onChange(of: isEmergency) { newValue in
                            selectedImage = newValue ? emergencyImages.first! : regularImages.first!
                            print("Emergency toggled: \(newValue), default image: \(selectedImage)")
                        }

                    TextField("Title", text: $title)
                        .textFieldStyle(.roundedBorder)

                    TextField("Description", text: $description)
                        .textFieldStyle(.roundedBorder)

                    TextField("Amount (optional)", text: $amount)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)

                    Picker("Select Image", selection: $selectedImage) {
                        ForEach(isEmergency ? emergencyImages : regularImages, id: \.self) {
                            Text($0.replacingOccurrences(of: ".jpeg", with: "").replacingOccurrences(of: ".jpg", with: ""))
                        }
                    }
                    .pickerStyle(.menu)
                    .padding(.top, 4)

                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Text("Or Pick Custom Image")
                            .foregroundColor(.blue)
                    }
                    .onChange(of: selectedPhoto) { newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self),
                               let uiImage = UIImage(data: data) {
                                selectedUIImage = uiImage
                                print("✅ Custom image selected")
                            }
                        }
                    }
                }

                Text("Live Preview")
                    .font(.headline)

                PreviewEventCard(
                    imageName: selectedImage,
                    title: title,
                    description: description,
                    amount: amount,
                    isEmergency: isEmergency,
                    customUIImage: selectedUIImage
                )

                Button("Submit") {
                    submitEvent()
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(hexString: "#FFA238"))
                .foregroundColor(.white)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .padding()
        }
        .navigationTitle("New Event")
        .alert("Title is required", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        }
    }

    private func submitEvent() {
        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else {
            showAlert = true
            print("❌ Title is empty")
            sendNotification(title: "Event Creation Failed", body: "Title is required.")
            return
        }

        guard let userEmail = UserDefaults.standard.string(forKey: "userEmail") else {
            sendNotification(title: "Event Creation Failed", body: "User email is missing.")
            return
        }

        if let image = selectedUIImage, let imageData = image.jpegData(compressionQuality: 0.8) {
            // Custom image selected → upload first
            uploadImage(email: userEmail, eventId: UUID().uuidString, imageData: imageData)
        } else {
            // No custom image → just submit with imageName
            submitEventToServer(uploadedImagePath: nil)
        }
    }

    private func uploadImage(email: String, eventId: String, imageData: Data) {
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/hackaton/upload") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        body.append(convertFormField(named: "email", value: email, using: boundary))
        body.append(convertFormField(named: "eventId", value: eventId, using: boundary))
        body.append(convertFileData(fieldName: "image",
                                    fileName: "customImage.jpg",
                                    mimeType: "image/jpeg",
                                    fileData: imageData,
                                    using: boundary))

        body.appendString("--\(boundary)--\r\n")
        request.httpBody = body

        URLSession.shared.uploadTask(with: request, from: body) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    sendNotification(title: "Image Upload Failed", body: error.localizedDescription)
                    return
                }

                guard let data = data,
                      let responseDict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let uploadedImagePath = responseDict["imagePath"] as? String else {
                    sendNotification(title: "Image Upload Failed", body: "Could not get uploaded image path.")
                    return
                }

                print("✅ Image uploaded to \(uploadedImagePath)")
                submitEventToServer(uploadedImagePath: uploadedImagePath)
            }
        }.resume()
    }

    private func submitEventToServer(uploadedImagePath: String?) {
        guard let userEmail = UserDefaults.standard.string(forKey: "userEmail"),
              let url = URL(string: "https://media-storage-hackaton.onrender.com/events/create") else {
            sendNotification(title: "Event Creation Failed", body: "User email or URL is invalid.")
            return
        }

        var payload: [String: Any] = [
            "title": title,
            "description": description,
            "amount": amount.isEmpty ? NSNull() : (Int(amount) ?? 0),
            "isEmergency": isEmergency,
            "creatorEmail": userEmail
        ]

        if let uploadedPath = uploadedImagePath {
            payload["uploadedImagePath"] = uploadedPath
        } else {
            payload["imageName"] = selectedImage
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: payload)

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    sendNotification(title: "Event Creation Failed", body: "Network error: \(error.localizedDescription)")
                    return
                }
                sendNotification(title: "Event Created", body: "Your event \"\(title)\" was created successfully.")
                dismiss()
            }
        }.resume()
    }

    // Helper to create form field
    private func convertFormField(named name: String, value: String, using boundary: String) -> Data {
        var fieldString = "--\(boundary)\r\n"
        fieldString += "Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n"
        fieldString += "\(value)\r\n"
        return Data(fieldString.utf8)
    }

    // Helper to create file field
    private func convertFileData(fieldName: String, fileName: String, mimeType: String, fileData: Data, using boundary: String) -> Data {
        var data = Data()
        data.appendString("--\(boundary)\r\n")
        data.appendString("Content-Disposition: form-data; name=\"\(fieldName)\"; filename=\"\(fileName)\"\r\n")
        data.appendString("Content-Type: \(mimeType)\r\n\r\n")
        data.append(fileData)
        data.appendString("\r\n")
        return data
    }
}

// Helps to give default url instead of default_events
func getFullImageURL(from imagePath: String) -> URL? {
    let baseURL = "https://amir2501.github.io/media-storage-for-connect/hackaton/"

    if imagePath.contains("/default_events/") {
        // Extract the filename
        let filename = (imagePath as NSString).lastPathComponent
        return URL(string: baseURL + filename)
    } else {
        // If it's already a full URL or custom uploaded path
        return URL(string: "https://media-storage-hackaton.onrender.com\(imagePath)")
    }
}

// Helper to append string to Data
extension Data {
    mutating func appendString(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
