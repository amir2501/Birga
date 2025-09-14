//
//  ProjectCardView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/15/25.
//
import SwiftUI

struct ProjectCardView: View {
    let project: Project
    @Environment(\.colorScheme) var colorScheme

    var progress: Double {
        project.targetAmount == 0 ? 0 : project.investedAmount / project.targetAmount
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Title
            Text(project.title)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color(hexString: "#FFA238"))
                .lineLimit(2)

            // Description
            Text(project.description)
                .font(.system(size: 14))
                .foregroundColor(.black.opacity(0.7))
                .lineLimit(3)

            // Progress bar with percentage
            VStack(alignment: .leading, spacing: 6) {
                ProgressView(value: progress)
                    .tint(Color(hexString: "#FFA238"))
                    .frame(height: 8)
                    .background(
                        Capsule()
                            .fill(Color(hexString: "#FFA238").opacity(0.2))
                    )
                    .clipShape(Capsule())

                Text("\(Int(progress * 100))% funded")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            // Investment numbers
            HStack {
                Label {
                    Text(formattedAmount(project.investedAmount))
                } icon: {
                    Image(systemName: "arrow.up.forward")
                        .foregroundColor(Color(hexString: "#FFA238"))
                }

                Spacer()

                Label {
                    Text(formattedAmount(project.targetAmount))
                } icon: {
                    Image(systemName: "target")
                        .foregroundColor(.gray)
                }
            }
            .font(.footnote)
        }
        .padding()
        .background(Color(hexString: "#FFF8E8"))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(hexString: "#FFA238"), lineWidth: 1.5)
        )
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }

    private func formattedAmount(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "$"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$0"
    }
}
