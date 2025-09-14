//
//  AddCardView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/29/25.
//

import SwiftUI

struct AddCardView: View {
    @State private var cardNumber: String = ""
    @State private var cardHolder: String = ""
    @State private var expiryDate: String = ""
    @State private var cvv: String = ""
    @State private var isFlipped = false
    @FocusState private var focusedField: Field?

    enum Field: Hashable {
        case number, name, expiry, cvv
    }

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                if isFlipped {
                    cardBackView
                        .transition(.cardFlip)
                } else {
                    cardFrontView
                        .transition(.cardFlip)
                }
            }
            .frame(width: 320, height: 200)
            .padding()

            VStack(spacing: 16) {
                TextField("Card Number", text: Binding(
                    get: { cardNumber },
                    set: {
                        let cleaned = $0.replacingOccurrences(of: "\\D", with: "", options: .regularExpression)
                        cardNumber = stride(from: 0, to: cleaned.count, by: 4).map {
                            let start = cleaned.index(cleaned.startIndex, offsetBy: $0)
                            let end = cleaned.index(start, offsetBy: 4, limitedBy: cleaned.endIndex) ?? cleaned.endIndex
                            return String(cleaned[start..<end])
                        }.joined(separator: " ")
                    }))
                .keyboardType(.numberPad)
                .onTapGesture {
                    withAnimation { isFlipped = false }
                }
                .onChange(of: cardNumber) { _ in checkIfFrontComplete() }
                .focused($focusedField, equals: .number)
                .textFieldStyle(.roundedBorder)

                TextField("Card Holder", text: $cardHolder)
                    .onTapGesture {
                        withAnimation { isFlipped = false }
                    }
                    .onChange(of: cardHolder) { _ in checkIfFrontComplete() }
                    .focused($focusedField, equals: .name)
                    .textFieldStyle(.roundedBorder)

                TextField("Expiry Date (MM/YY)", text: $expiryDate)
                    .keyboardType(.numbersAndPunctuation)
                    .onTapGesture {
                        withAnimation { isFlipped = false }
                    }
                    .onChange(of: expiryDate) { _ in checkIfFrontComplete() }
                    .focused($focusedField, equals: .expiry)
                    .textFieldStyle(.roundedBorder)

                TextField("CVV", text: $cvv)
                    .keyboardType(.numberPad)
                    .onTapGesture {
                        withAnimation { isFlipped = true }
                    }
                    .focused($focusedField, equals: .cvv)
                    .textFieldStyle(.roundedBorder)
            }
            .padding()

            Spacer()
        }
        .navigationTitle("Add Card")
        .navigationBarTitleDisplayMode(.inline)
    }

    var cardFrontView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.purple, Color.blue]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)

            VStack {
                HStack {
                    Spacer()
                    Text("VISA")
                        .font(.title.bold())
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding([.top, .trailing], 16)

                Spacer()

                HStack {
                    Text(cardNumber.isEmpty ? "XXXX XXXX XXXX XXXX" : cardNumber)
                        .font(.title2.monospacedDigit())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal)

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Card Holder")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                        Text(cardHolder.isEmpty ? "FULL NAME" : cardHolder.uppercased())
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }

                    Spacer()

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Expires")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                        Text(expiryDate.isEmpty ? "MM/YY" : expiryDate)
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 16)
            }
            .padding()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, -16)
        .frame(height: 220)
    }

    var cardBackView: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.black, Color.gray]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 12) {
                Rectangle()
                    .fill(Color.gray.opacity(0.8))
                    .frame(height: 40)
                    .cornerRadius(6)
                    .padding(.horizontal)

                HStack {
                    Spacer()
                    Text(cvv.isEmpty ? "CVV" : cvv)
                        .font(.body.monospacedDigit())
                        .padding(8)
                        .background(Color.white)
                        .cornerRadius(8)
                        .padding(.trailing)
                }
            }
            .padding(.top, 32)
        }
    }

    private func checkIfFrontComplete() {
        let cleanedCard = cardNumber.replacingOccurrences(of: " ", with: "")
        if cleanedCard.count == 16 &&
           !cardHolder.trimmingCharacters(in: .whitespaces).isEmpty &&
           expiryDate.count == 5 {
            withAnimation {
                isFlipped = true
            }
        }
    }
}

#Preview {
    NavigationStack {
        AddCardView()
    }
}
