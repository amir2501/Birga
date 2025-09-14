//
//  EventDetailView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/14/25.
//

import SwiftUI
import MapKit

struct Place: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
}

struct Comment: Identifiable {
    let id = UUID()
    let user: String
    let message: String
}

struct MenuItem: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let imageURL: String
    let isUnhealthyFor: [String]
}

struct EventDetailView: View {
    let event: UserEvent
    @AppStorage("userEmail") private var userEmail = ""
    
    @State private var comments: [Comment] = []
    @State private var newComment: String = ""
    @FocusState private var isInputFocused: Bool
    
    @State private var places: [Place] = []
    
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 41.3111, longitude: 69.2797),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )

    @State private var mockMenu: [MenuItem] = [
        MenuItem(name: "Chocolate Cake", description: "Rich and creamy dessert.", imageURL: "https://amir2501.github.io/media-storage-for-connect/hackaton/cake.jpeg?raw=true", isUnhealthyFor: ["Diabetes"]),
        MenuItem(name: "Fried Chicken", description: "Crispy fried chicken.", imageURL: "https://amir2501.github.io/media-storage-for-connect/hackaton/fried-chicken.jpeg?raw=true", isUnhealthyFor: ["High Cholesterol"]),
        MenuItem(name: "Fruit Salad", description: "Fresh mixed fruits.", imageURL: "https://amir2501.github.io/media-storage-for-connect/hackaton/fruit-salad.jpeg?raw=true", isUnhealthyFor: []),
        MenuItem(name: "Sweet Tea", description: "Iced tea with sugar.", imageURL: "https://amir2501.github.io/media-storage-for-connect/hackaton/ice-tea.jpeg?raw=true", isUnhealthyFor: ["Diabetes"])
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
//                TestImageView()
                // Image Banner
                AsyncImage(url: URL(string: event.imageURL)) { phase in
                    switch phase {
                    case .empty:
                        Color.gray.frame(height: 220).cornerRadius(12)
                    case .success(let image):
                        image.resizable()
                            .scaledToFill()
                            .frame(height: 220)
                            .clipped()
                            .cornerRadius(12)
                    case .failure:
                        Color.red.frame(height: 220).cornerRadius(12)
                    @unknown default:
                        EmptyView()
                    }
                }

                Text(event.name)
                    .font(.title.bold())

                // Event Type
                Group {
                    switch event.eventType {
                    case .emergency(let message):
                        Text("🚨 Emergency: \(message)")
                            .foregroundColor(.red)
                            .fontWeight(.semibold)

                    case .birthday(let date):
                        Text("🎂 Birthday: \(formattedDate(date))")
                        commentsSection()

                    case .other(let title, let date):
                        Text("📅 \(title): \(formattedDate(date))")
                        commentsSection()
                    }
                }

                if let date = event.date {
                    Text("🗓 Date: \(formattedDate(date))")
                        .foregroundColor(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Event Detail")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadMockComments()
            places = generateRandomPlaces()
            logImageURLs()
        }
    }

    // MARK: - Components

    private func commentsSection() -> some View {
        VStack(alignment: .leading, spacing: 20) {

            // Map Section
            Text("📍 Location")
                .font(.headline)

            Map(coordinateRegion: $region, annotationItems: places) { place in
                MapMarker(coordinate: place.coordinate, tint: .blue)
            }
            .frame(height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(radius: 4)

            // Menu Grid
            Text("🍽 Menu")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: UIScreen.main.bounds.width * 0.4), spacing: 12)], spacing: 16) {
                ForEach(mockMenu) { item in
                    VStack(alignment: .leading, spacing: 6) {
                        AsyncImage(url: URL(string: item.imageURL)) { phase in
                            switch phase {
                            case .empty:
                                Color.gray.frame(height: 100).cornerRadius(8)
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(height: 100)
                                    .clipped()
                                    .cornerRadius(8)
                            case .failure:
                                Color.red.frame(height: 100).cornerRadius(8)
                            @unknown default:
                                EmptyView()
                            }
                        }

                        Text(item.name)
                            .font(.subheadline.bold())

                        Text(item.description)
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if !item.isUnhealthyFor.isEmpty {
                            Text("⚠️ Avoid if: \(item.isUnhealthyFor.joined(separator: ", "))")
                                .font(.caption2)
                                .foregroundColor(.red)
                        }
                    }
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                }
            }

            // Comments Section
            Text("💬 Comments")
                .font(.headline)

            ForEach(comments) { comment in
                VStack(alignment: .leading, spacing: 6) {
                    Text(comment.user)
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text(comment.message)
                        .padding(8)
                        .background(Color(.systemGray5))
                        .cornerRadius(8)
                }
            }

            // Add Comment Field
            HStack {
                TextField("Write a comment...", text: $newComment)
                    .textFieldStyle(.roundedBorder)
                    .focused($isInputFocused)

                Button("Send") {
                    guard !newComment.isEmpty else { return }
                    comments.append(Comment(user: userEmail, message: newComment))
                    newComment = ""
                    isInputFocused = false
                }
                .buttonStyle(.borderedProminent)
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isInputFocused = false
                    }
                }
            }
        }
        .padding(.top)
    }

    // MARK: - Helpers

    private func loadMockComments() {
        let users = ["Alice", "Bob", "Charlie", "Diana", "Eve"]
        let messages = [
            "Looks awesome!",
            "I'm coming!",
            "When exactly?",
            "Sounds great!",
            "Excited!"
        ]
        comments = (0..<5).map { _ in
            Comment(user: users.randomElement()!, message: messages.randomElement()!)
        }
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    private func generateRandomPlaces() -> [Place] {
        let baseLat = 41.3111
        let baseLon = 69.2797
        let names = ["Cafe Bon"]
        return names.map {
            Place(name: $0, coordinate: CLLocationCoordinate2D(
                latitude: baseLat + Double.random(in: -0.01...0.01),
                longitude: baseLon + Double.random(in: -0.01...0.01))
            )
        }
    }

    private func logImageURLs() {
        print("🖼 Event Image: \(event.imageURL)")
        for item in mockMenu {
            print("🍽 Menu Image: \(item.imageURL)")
        }
    }
}

struct TestImageView: View {
    var body: some View {
        VStack(spacing: 20) {
            AsyncImage(url: URL(string: "https://amir2501.github.io/media-storage-for-connect/hackaton/fruit-salad.jpeg")) { phase in
                switch phase {
                case .empty: ProgressView()
                case .success(let image): image.resizable().scaledToFit()
                case .failure: Color.red
                @unknown default: EmptyView()
                }
            }
            .frame(height: 150)
        }
        .padding()
    }
}
