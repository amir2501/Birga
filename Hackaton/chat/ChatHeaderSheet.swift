//
//  ChatHeaderSheet.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/28/25.
//
import SwiftUI

struct Profile: Codable, Identifiable {
    let email: String
    let name: String?

    var id: String { email }
}

func colorForEmail(_ email: String) -> Color {
    let hash = abs(email.hashValue)
    let colors: [Color] = [.red, .blue, .green, .orange, .purple, .pink, .teal, .indigo, .brown]
    return colors[hash % colors.count]
}

class ChatManager {
    static let shared = ChatManager()
    var currentUserEmail: String = "user@example.com"
}

extension Event {
    var dateString: String {
        guard let createdAt = createdAt else { return "Unknown Date" }

        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: createdAt) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .long
            return displayFormatter.string(from: date)
        } else {
            return "Invalid Date"
        }
    }
}

struct ChatHeaderDetailView: View {
    let chat: Chat
    @State private var profiles: [Profile] = []
    @State private var events: [Event] = []
    @Environment(\.dismiss) var dismiss
    @State private var didLoad = false
    
    @State private var selectedProfile: Profile? = nil
    @State private var showProfileSheet = false

    
    
    var body: some View {
        NavigationView {
            ScrollView {
                if chat.isGroup == true {
                    VStack(alignment: .leading) {
                        Text("Group Members")
                            .font(.headline)
                            .padding([.top, .horizontal])

                        ForEach(profiles, id: \.email) { profile in
                            Button {
                                selectedProfile = profile
                                showProfileSheet = true
                            } label: {
                                HStack {
                                    avatar(for: profile.email)
                                    Text(profile.name ?? emailToName(profile.email))
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                            .buttonStyle(PlainButtonStyle()) // Removes default button styling
                        }

                        Divider().padding(.vertical)

                        GroupEventsCalendarView(events: events)
                    }
                } else if let user = profiles.first {
                    VStack(spacing: 16) {
                        avatar(for: user.email, size: 80)
                        Text(user.name ?? emailToName(user.email))
                            .font(.title2.bold())
                        Text(user.email).foregroundColor(.gray)
                        Spacer()
                    }
                    .padding()
                } else {
                    ProgressView("Loading...")
                }
            }
            .navigationTitle(chat.isGroup == true ? (chat.groupName ?? "Group Info") : "User Profile")
            .task {
                guard !didLoad else { return }
                didLoad = true
                loadProfilesAndEvents()
            }
            
            .sheet(isPresented: $showProfileSheet) {
                if let profile = selectedProfile {
                    let initial = String(profile.email.prefix(1)).uppercased()
                    let color = colorForEmail(profile.email)
                    UserProfileSheet(email: profile.email, avatarColor: color, avatarInitial: initial)
                }
            }
        }
        
        .onAppear {
            selectedProfile = nil 
        }
        
    }

    func avatar(for email: String, size: CGFloat = 40) -> some View {
        let color = colorForEmail(email)
        let initial = String(email.prefix(1)).uppercased()

        return Circle()
            .fill(color)
            .frame(width: size, height: size)
            .overlay(Text(initial).foregroundColor(.white).bold())
    }

    func loadProfilesAndEvents() {
        if chat.isGroup == true {
            Task {
                let fetchedProfiles = await fetchProfiles(for: chat.participants)
                await MainActor.run {
                    self.profiles = fetchedProfiles
                }

                let fetchedEvents = await fetchEventsByCreators(emails: chat.participants)
                await MainActor.run {
                    self.events = fetchedEvents
                }
            }
        } else {
            if let other = chat.participants.first(where: { $0 != ChatManager.shared.currentUserEmail }) {
                Task {
                    if let profile = await fetchProfile(for: other) {
                        await MainActor.run {
                            self.profiles = [profile]
                        }
                    }
                }
            }
        }
    }

    private func convertToUserEvent(_ event: Event) -> UserEvent {
        let defaultBaseURL = "https://amir2501.github.io/media-storage-for-connect/hackaton/"
        let backendBaseURL = "https://media-storage-hackaton.onrender.com"

        // Assuming `imagePath` is a field in Event
        let imagePath = event.imagePath ?? ""
        let isDefault = imagePath.contains("/default_events/")

        let finalImageURL = isDefault
            ? defaultBaseURL + (imagePath as NSString).lastPathComponent
            : backendBaseURL + imagePath

        // Parse the date
        let formatter = ISO8601DateFormatter()
        let parsedDate = event.createdAt.flatMap { formatter.date(from: $0) } ?? Date()

        let eventType: EventType = event.isEmergency
            ? .emergency(event.description)
            : (event.title.lowercased().contains("birthday")
                ? .birthday(parsedDate)
                : .other(event.description, parsedDate))

        return UserEvent(
            name: event.title,
            imageURL: finalImageURL,
            eventType: eventType,
            date: parsedDate
        )
    }

    struct GroupEventsCalendarView: View {
        let events: [Event]

        var groupedEvents: [String: [Event]] {
            Dictionary(grouping: events, by: { $0.dateString })
        }

        var body: some View {
            VStack(alignment: .leading) {
                Text("Group Events")
                    .font(.headline)
                    .padding([.top, .horizontal])

                ForEach(groupedEvents.keys.sorted(), id: \.self) { date in
                    EventSection(date: date, events: groupedEvents[date] ?? [])
                }
            }
        }
    }

    struct EventSection: View {
        let date: String
        let events: [Event]

        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                Text(date)
                    .font(.title3.bold())
                    .padding(.horizontal)
                    .padding(.top, 8)

                ForEach(events, id: \.id) { event in
                    NavigationLink(destination: EventDetailView(event: convertToUserEvent(event))) {
                        EventCard(event: event)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }

        private func convertToUserEvent(_ event: Event) -> UserEvent {
            let defaultBaseURL = "https://amir2501.github.io/media-storage-for-connect/hackaton/"
            let backendBaseURL = "https://media-storage-hackaton.onrender.com"

            // Assuming `imagePath` is a field in Event
            let imagePath = event.imagePath ?? ""
            let isDefault = imagePath.contains("/default_events/")

            let finalImageURL = isDefault
                ? defaultBaseURL + (imagePath as NSString).lastPathComponent
                : backendBaseURL + imagePath

            // Parse the date
            let formatter = ISO8601DateFormatter()
            let parsedDate = event.createdAt.flatMap { formatter.date(from: $0) } ?? Date()

            let eventType: EventType = event.isEmergency
                ? .emergency(event.description)
                : (event.title.lowercased().contains("birthday")
                    ? .birthday(parsedDate)
                    : .other(event.description, parsedDate))

            return UserEvent(
                name: event.title,
                imageURL: finalImageURL,
                eventType: eventType,
                date: parsedDate
            )
        }
    }

    struct EventCard: View {
        let event: Event

        var body: some View {
            HStack(alignment: .top, spacing: 12) {
                Circle()
                    .fill(colorForEmail(event.creatorEmail))
                    .frame(width: 10, height: 10)
                    .padding(.top, 6)

                VStack(alignment: .leading, spacing: 4) {
                    Text(event.title)
                        .font(.headline)

                    Text(event.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text("By: \(emailToName(event.creatorEmail))")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
            .padding(.horizontal)
        }
    }
}

// MARK: - Network Calls

func fetchProfiles(for emails: [String]) async -> [Profile] {
    await withTaskGroup(of: Profile?.self) { group in
        for email in emails {
            group.addTask {
                await fetchProfile(for: email)
            }
        }

        var results: [Profile] = []

        for await profile in group {
            if let profile = profile {
                results.append(profile)
            }
        }

        return results
    }
}

func emailToName(_ email: String) -> String {
    email.components(separatedBy: "@").first?.capitalized ?? email
}

func fetchProfile(for email: String) async -> Profile? {
    guard let url = URL(string: "https://media-storage-hackaton.onrender.com/profile?email=\(email)&type=1") else {
        print("❌ Invalid profile URL for \(email)")
        return nil
    }

    do {
        let (data, _) = try await URLSession.shared.data(from: url)

        if let jsonString = String(data: data, encoding: .utf8) {
            print("📦 Raw JSON for \(email): \(jsonString)")
        }

        let profile = try JSONDecoder().decode(Profile.self, from: data)
        return profile
    } catch {
        print("❌ Failed to load profile for \(email): \(error)")
        return nil
    }
}

func fetchEventsByCreators(emails: [String]) async -> [Event] {
    guard let url = URL(string: "https://media-storage-hackaton.onrender.com/events") else {
        print("❌ Invalid events URL")
        return []
    }

    do {
        let (data, _) = try await URLSession.shared.data(from: url)
        let allEvents = try JSONDecoder().decode([Event].self, from: data)
        let filtered = allEvents.filter { emails.contains($0.creatorEmail) }
        return filtered
    } catch {
        print("❌ Failed to fetch events: \(error)")
        return []
    }
}
