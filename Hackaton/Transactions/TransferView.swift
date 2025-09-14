//
//  TransferView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/6/25.
//


import SwiftUI

struct TransferView: View {
    @AppStorage("userEmail") private var senderEmail = ""
    @State private var recipientEmail: String
    @State private var amount: String
    
    init(prefilledEmail: String = "", prefilledAmount: String = "") {
        _recipientEmail = State(initialValue: prefilledEmail)
        _amount = State(initialValue: prefilledAmount)
    }
    
    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Send Money")
                    .font(.largeTitle)
                    .bold()

                TextField("Recipient Email", text: $recipientEmail)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)

                TextField("Amount", text: $amount)
                    .keyboardType(.numberPad)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)

                Button("Send") {
                    transferMoney()
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 10)

                Spacer()
            }
            .padding()
            .alert("Info", isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
        }
    }

    func transferMoney() {
        guard !recipientEmail.isEmpty,
              let transferAmount = Int(amount),
              transferAmount > 0,
              senderEmail != recipientEmail else {
            alertMessage = "Please check email and amount"
            showAlert = true
            return
        }

        let payload: [String: Any] = [
            "from": senderEmail,
            "to": recipientEmail,
            "amount": transferAmount
        ]

        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/transfer"),
              let httpBody = try? JSONSerialization.data(withJSONObject: payload) else {
            alertMessage = "Failed to build request"
            showAlert = true
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = httpBody

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    alertMessage = "Error: \(error.localizedDescription)"
                } else if let data = data,
                          let result = try? JSONDecoder().decode(TransferResponse.self, from: data) {
                    alertMessage = "Transfer successful. Your new balance is $\(result.money)"
                } else {
                    alertMessage = "Something went wrong."
                }
                showAlert = true
            }
        }.resume()
    }
}

struct TransferResponse: Codable {
    let money: Int
}


#Preview {
    TransferView()
}
