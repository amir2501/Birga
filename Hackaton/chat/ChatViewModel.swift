//
//  ChatViewModel.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/24/25.
//
import Foundation
import Combine
import UIKit

class ChatViewModel: ObservableObject {
    @Published var chats: [Chat] = []
    @Published var selectedChat: Chat?
    @Published var currentUserEmail: String = ""

    let baseURL = "https://media-storage-hackaton.onrender.com"

    func loadChats() {
        guard !currentUserEmail.isEmpty else {
            print("❌ No current user email set")
            return
        }

        guard let url = URL(string: "\(baseURL)/chats?email=\(currentUserEmail)&type=1") else {
            print("❌ Invalid chats URL")
            return
        }

        print("📡 Loading chats for: \(currentUserEmail)")

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("❌ Error loading chats: \(error.localizedDescription)")
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                print("✅ Chats response code: \(httpResponse.statusCode)")
            }

            guard let data = data else {
                print("❌ No data received for chats")
                return
            }

            do {
                let decoded = try JSONDecoder().decode([Chat].self, from: data)
                DispatchQueue.main.async {
                    self.chats = decoded
                    print("✅ Loaded \(decoded.count) chats")
//                    print(decoded)
                }
            } catch {
                print("❌ Failed to decode chats: \(error)")
                print("📦 Raw response: \(String(data: data, encoding: .utf8) ?? "N/A")")
            }
        }.resume()
    }

    func sendMessage(to: String, message: String) {
        guard !currentUserEmail.isEmpty else {
            print("❌ Cannot send message: currentUserEmail is empty")
            return
        }

        guard let url = URL(string: "\(baseURL)/chats/send") else {
            print("❌ Invalid send message URL")
            return
        }

        let body: [String: Any] = [
            "from": currentUserEmail,
            "to": to,
            "message": message,
            "type": 1
        ]

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        print("📨 Sending message from \(currentUserEmail) to \(to): \(message)")

        URLSession.shared.dataTask(with: req) { data, response, error in
            if let error = error {
                print("❌ Error sending message: \(error.localizedDescription)")
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                print("✅ Send message response code: \(httpResponse.statusCode)")
            }

            DispatchQueue.main.async {
                self.loadChats()
            }
        }.resume()
    }

    func sendGroupMessage(to chatId: String, message: String) {
        guard !currentUserEmail.isEmpty else {
            print("❌ Cannot send group message: currentUserEmail is empty")
            return
        }

        guard let url = URL(string: "\(baseURL)/chats/group/send") else {
            print("❌ Invalid group message URL")
            return
        }

        let body: [String: Any] = [
            "chatId": chatId,
            "from": currentUserEmail,
            "message": message,
            "type": 1
        ]

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        print("📨 Sending group message to \(url)")

        URLSession.shared.dataTask(with: req) { data, response, error in
            if let error = error {
                print("❌ Error sending group message: \(error.localizedDescription)")
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                print("✅ Group message response code: \(httpResponse.statusCode)")
            }

            DispatchQueue.main.async {
                self.loadChats()
            }
        }.resume()
    }

    func sendImage(to: String, chatId: String, image: UIImage) {
        guard let url = URL(string: "\(baseURL)/chats/sendImage") else {
            print("❌ Invalid sendImage URL")
            return
        }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"

        let boundary = UUID().uuidString
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        let imageData = image.jpegData(compressionQuality: 0.8) ?? Data()
        var body = Data()

        body.append(convertFormField(named: "from", value: currentUserEmail, using: boundary))
        body.append(convertFormField(named: "to", value: to, using: boundary))
        body.append(convertFormField(named: "chatId", value: chatId, using: boundary))
        body.append(convertFormField(named: "type", value: "1", using: boundary))
        body.append(convertFileData(fieldName: "image", fileName: "image.jpg", mimeType: "image/jpeg", fileData: imageData, using: boundary))
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        req.httpBody = body

        URLSession.shared.dataTask(with: req) { data, response, error in
            if let error = error {
                print("❌ Error sending image: \(error.localizedDescription)")
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                print("✅ Image message response code: \(httpResponse.statusCode)")
            }

            DispatchQueue.main.async {
                self.loadChats()
            }
        }.resume()
    }

    func sendGroupImage(chatId: String, image: UIImage) {
        // Currently, backend only supports /chats/sendImage for images
        // We reuse the same endpoint by setting 'to' as empty or handling in backend
        sendImage(to: "", chatId: chatId, image: image)
    }

    private func convertFormField(named name: String, value: String, using boundary: String) -> Data {
        var fieldData = "--\(boundary)\r\n".data(using: .utf8)!
        fieldData += "Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!
        fieldData += "\(value)\r\n".data(using: .utf8)!
        return fieldData
    }

    private func convertFileData(fieldName: String, fileName: String, mimeType: String, fileData: Data, using boundary: String) -> Data {
        var data = Data()
        data.append("--\(boundary)\r\n".data(using: .utf8)!)
        data.append("Content-Disposition: form-data; name=\"\(fieldName)\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        data.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        data.append(fileData)
        data.append("\r\n".data(using: .utf8)!)
        return data
    }
    
}


