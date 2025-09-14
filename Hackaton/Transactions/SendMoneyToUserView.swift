//
//  SendMoneyToUserView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/6/25.
//


import SwiftUI
import LocalAuthentication

struct SendMoneyToUserView: View {
    let recipientName: String
    @AppStorage("userEmail") private var userEmail = ""
    @State private var amount = ""
    @State private var isAuthenticating = false
    @State private var showSuccess = false

    var body: some View {
        VStack(spacing: 20) {
            Text("Send to \(recipientName)")
                .font(.largeTitle)
                .bold()

            TextField("Enter amount", text: $amount)
                .keyboardType(.numberPad)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)

            Button("Send Money") {
                authenticateAndSend()
            }
            .buttonStyle(.borderedProminent)
            .disabled(amount.isEmpty)

            if isAuthenticating {
                ProgressView("Authenticating...")
            }

            if showSuccess {
                Text("✅ Successfully Sent!")
                    .foregroundColor(.green)
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Send Money")
    }

    func authenticateAndSend() {
        isAuthenticating = true

        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Confirm with Face ID"

            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, _ in
                DispatchQueue.main.async {
                    isAuthenticating = false
                    if success {
                        sendMoney()
                    }
                }
            }
        } else {
            // fallback if no Face ID
            isAuthenticating = false
            sendMoney()
        }
    }

    func sendMoney() {
        guard let intAmount = Int(amount),
              let url = URL(string: "https://media-storage-hackaton.onrender.com/updateMoney?type=send") else { return }

        let body: [String: Any] = [
            "from": userEmail,
            "to": recipientName,
            "amount": intAmount
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { _, _, _ in
            DispatchQueue.main.async {
                showSuccess = true
                amount = ""
            }
        }.resume()
    }
}