//
//  TransactionHistoryView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/23/25.
//


import SwiftUI
import LocalAuthentication

struct TransactionHistoryView: View {
    @State private var transactions: [TransactionItem] = [
        TransactionItem(title: "Dinner", amount: 35, date: Date()),
        TransactionItem(title: "Gift", amount: 50, date: Date().addingTimeInterval(-86400)),
        TransactionItem(title: "Movie", amount: 15, date: Date().addingTimeInterval(-172800)),
    ]

    @State private var isUnlocked = false

    var body: some View {
        Group {
            if isUnlocked {
                List(transactions) { tx in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(tx.title)
                                .font(.headline)
                            Text(tx.date, style: .date)
                                .font(.caption)
                        }
                        Spacer()
                        Text("-$\(tx.amount, specifier: "%.2f")")
                            .foregroundColor(.red)
                    }
                }
                .navigationTitle("Transactions")
            } else {
                VStack(spacing: 20) {
                    Text("Face ID Required")
                        .font(.headline)
                    Button("Unlock") {
                        authenticate()
                    }
                }
            }
        }
        .onAppear {
            authenticate()
        }
    }

    func authenticate() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "View Transactions") { success, _ in
                DispatchQueue.main.async {
                    self.isUnlocked = success
                }
            }
        }
    }
}