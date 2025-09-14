//
//  NewChatView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/24/25.
//


import SwiftUI

struct NewChatView: View {
    @Environment(\.dismiss) var dismiss
    @State private var recipientEmail = ""
    @State private var message = ""
    @State private var showAlert = false
    @State private var alertMessage = ""

    let currentUserEmail: String
    let baseURL = "https://media-storage-hackaton.onrender.com"

    var body: some View {
        VStack(spacing: 20) {
            Text("Start a New Chat")
                .font(.title2)
                .bold()

            TextField("Enter recipient's email", text: $recipientEmail)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)

            Button("Create Chat") {
                createChat()
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)

            Spacer()
        }
        .padding()
        .alert("Info", isPresented: $showAlert) {
            Button("OK", role: .cancel) { dismiss() }
        } message: {
            Text(alertMessage)
        }
    }

    func createChat() {
        guard !recipientEmail.isEmpty, recipientEmail != currentUserEmail else {
            alertMessage = "Please enter a valid user email"
            showAlert = true
            return
        }

        guard let url = URL(string: "\(baseURL)/chats/create") else { return }

        let body: [String: Any] = [
            "from": currentUserEmail,
            "to": recipientEmail,
            "type": 1
        ]

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: req) { data, _, _ in
            if let data = data,
               let result = try? JSONDecoder().decode([String: Chat].self, from: data),
               result["chat"] != nil {
                DispatchQueue.main.async {
                    alertMessage = "Chat created successfully!"
                    showAlert = true
                }
            } else {
                DispatchQueue.main.async {
                    alertMessage = "Failed to create chat. Maybe user doesn't exist?"
                    showAlert = true
                }
            }
        }.resume()
    }
}
