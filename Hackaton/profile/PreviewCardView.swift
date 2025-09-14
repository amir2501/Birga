//
//  PreviewCardView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/12/25.
//
import SwiftUI

struct PreviewEventCard: View {
    var imageName: String
    var title: String
    var description: String
    var amount: String
    var isEmergency: Bool
    var customUIImage: UIImage? = nil

    var imageURL: URL? {
        URL(string: "https://amir2501.github.io/media-storage-for-connect/hackaton/\(imageName)")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let uiImage = customUIImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipped()
                    .cornerRadius(12)
            } else if let url = imageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(height: 180)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(height: 180)
                            .clipped()
                            .cornerRadius(12)
                    case .failure:
                        Color.red.frame(height: 180)
                    @unknown default:
                        EmptyView()
                    }
                }
            }

            Text(title.isEmpty ? "Event Title" : title)
                .font(.title2)
                .fontWeight(.bold)

            Text(description.isEmpty ? "Event description goes here..." : description)
                .font(.body)
                .foregroundColor(.secondary)

            if !amount.trimmingCharacters(in: .whitespaces).isEmpty {
                Text("$\(amount)")
                    .font(.headline)
                    .foregroundColor(.green)
            }

            if isEmergency {
                Text("🚨 Emergency")
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.top, 4)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .shadow(radius: 3)
    }
}
