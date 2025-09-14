//
//  OpenUzumBankView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/8/25.
//


import SwiftUI

struct OpenUzumBankView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("Open UzumBank")
                .font(.title)
                .bold()

            Button("🚀 Launch UzumBank App") {
                openUzumBankApp()
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(hexString: "#FFA238"))
            .foregroundColor(.white)
            .cornerRadius(12)

            Button("💸 Try Transfer Window") {
                openTransferWindow()
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(12)

            Button("🌐 Open Web Payment Page") {
                openWebPaymentLink()
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.orange)
            .foregroundColor(.white)
            .cornerRadius(12)

            Spacer()
        }
        .padding()
    }

    func openUzumBankApp() {
        if let url = URL(string: "uzumbank://") {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
            } else {
                print("⚠️ UzumBank app not installed or URL scheme not supported.")
            }
        }
    }

    func openTransferWindow() {
        // Try multiple possible deep links
        let candidateLinks = [
            "uzumbank://transfer",
            "uzumbank://sendmoney",
            "uzumbank://transfer?phone=998901234567&amount=10000",
            "uzumbank://pay?to=998901234567&amount=10000",
            "uzumbank://payment"
        ]

        for link in candidateLinks {
            if let url = URL(string: link), UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                return
            }
        }

        print("⚠️ No valid deep link worked — UzumBank may not support transfer deep links publicly.")
    }

    func openWebPaymentLink() {
        // Replace this with a real payment link you get from UzumBank API
        if let url = URL(string: "https://pay.uzumbank.uz/link/example123") {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    OpenUzumBankView()
}
