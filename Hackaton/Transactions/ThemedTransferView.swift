//
//  ThemedTransferView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/6/25.
//


import SwiftUI

struct ThemedTransferView: View {
    var title: String
    var emoji: String
    var themeColor: Color = .purple
    
    @AppStorage("userEmail") private var userEmail = ""
    @State private var recipientEmail = ""
    @State private var amount = ""
    @State private var sent = false

    var body: some View {
        ZStack {
            // Background Emoji Layer
            GeometryReader { geo in
                ForEach(0..<30, id: \.self) { i in
                    Text(emoji)
                        .font(.system(size: CGFloat.random(in: 40...100)))
                        .opacity(0.15)
                        .blur(radius: 5)
                        .position(
                            x: CGFloat.random(in: 0...geo.size.width),
                            y: CGFloat.random(in: 0...geo.size.height)
                        )
                }
            }
            .ignoresSafeArea()

            // Foreground Glass Blur + Content
            VStack(spacing: 24) {
                Text(title)
                    .font(.largeTitle.bold())
                    .foregroundColor(themeColor.opacity(0.9))
                    .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                    .padding(.top, 40)

                VStack(spacing: 16) {
                    TextField("Recipient Email", text: $recipientEmail)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.emailAddress)

                    TextField("Amount", text: $amount)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.numberPad)

                    Button(action: sendMoney) {
                        Text("Send Now")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(themeColor)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }

                    if sent {
                        Text("\(emoji) Sent Successfully!")
                            .foregroundColor(.green)
                    }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .padding()
            }
        }
    }

    func sendMoney() {
        guard let value = Int(amount), !recipientEmail.isEmpty, !userEmail.isEmpty else { return }

        let payload: [String: Any] = [
            "from": userEmail,
            "to": recipientEmail,
            "amount": value
        ]

        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/sendMoney"),
              let httpBody = try? JSONSerialization.data(withJSONObject: payload) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = httpBody

        URLSession.shared.dataTask(with: request) { _, _, _ in
            DispatchQueue.main.async {
                self.sent = true
                self.amount = ""
                self.recipientEmail = ""
            }
        }.resume()
    }
}

#Preview {
    ThemedTransferView(title: "Send Birthday Gift", emoji: "🎁")
}
