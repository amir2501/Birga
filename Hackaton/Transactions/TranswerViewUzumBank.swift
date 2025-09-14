//
//  TransferView 2.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/8/25.
//


import SwiftUI

struct TransferViewUzumBank: View {
    @State private var recipientPhone = ""
    @State private var amountText = ""
    @State private var isTransferring = false
    @State private var transferStatus: String?

    var body: some View {
        VStack(spacing: 20) {
            Text("Money Transfer")
                .font(.largeTitle)
                .bold()

            TextField("Recipient Phone Number", text: $recipientPhone)
                .keyboardType(.phonePad)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)

            TextField("Amount (UZS)", text: $amountText)
                .keyboardType(.numberPad)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)

            if isTransferring {
                ProgressView()
            } else {
                Button("Transfer") {
//                    transferMoney()
                    openUzumBankApp()
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(12)
            }

            if let status = transferStatus {
                Text(status)
                    .foregroundColor(.blue)
                    .padding()
            }

            Spacer()
        }
        .padding()
    }

    func transferMoney() {
        guard let amount = Int(amountText), !recipientPhone.isEmpty else {
            transferStatus = "Please enter valid details."
            return
        }

        isTransferring = true
        transferStatus = nil

        // Simulated backend URL – replace with your real one
        guard let url = URL(string: "https://your-server.com/api/transfer") else {
            transferStatus = "Invalid server URL"
            isTransferring = false
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload: [String: Any] = [
            "recipientPhone": recipientPhone,
            "amount": amount,
            "senderPhone": "998975458148" // replace with logged-in user’s phone
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: payload)

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                isTransferring = false

                if let error = error {
                    transferStatus = "Error: \(error.localizedDescription)"
                    return
                }

                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                    transferStatus = "✅ Transfer successful!"
                } else {
                    transferStatus = "❌ Transfer failed. Please try again."
                }
            }
        }.resume()
    }
    
    private func openUzumBankApp() {
        if let url = URL(string: "uzumbank://") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            } else {
                print("⚠️ UzumBank app not installed or URL scheme not supported.")
            }
        }
    }
}

#Preview {
    TransferViewUzumBank()
}
