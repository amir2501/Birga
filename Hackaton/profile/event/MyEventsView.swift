//
//  MyEventsView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/29/25.
//
import SwiftUI

struct MyEventsView: View {
    @AppStorage("userEmail") private var userEmail = ""

    @State private var events: [Event] = []
    @State private var editingEventID: String?
    @State private var editedTitle = ""
    @State private var editedDescription = ""
    @State private var editedAmount = ""

    var body: some View {
        List {
            Section(header: Text("My Events").font(.headline).padding(.leading, -16 )) {
                ForEach(events) { event in
                    if editingEventID == event.id {
                        editingRow(for: event)
                    } else {
                        eventRow(for: event)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("My Events")
        .onAppear(perform: fetchUserEvents)
    }

    // MARK: - View Builders

    @ViewBuilder
    private func eventRow(for event: Event) -> some View {
        NavigationLink(destination: EventDetailView(event: convertToUserEvent(event))) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(event.title)
                        .font(.headline)
                    if event.isEmergency {
                        Text("EMERGENCY")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(4)
                            .background(Color.red)
                            .cornerRadius(4)
                    }
                }

                if !event.description.isEmpty {
                    Text(event.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                if let amount = event.amount {
                    Text("Amount: $\(amount)")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
        }
        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            Button {
                beginEditing(event)
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.blue)
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                deleteEvent(id: event.id)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    @ViewBuilder
    private func editingRow(for event: Event) -> some View {
        VStack(spacing: 6) {
            TextField("Title", text: $editedTitle)
            TextField("Description", text: $editedDescription)
            TextField("Amount (optional)", text: $editedAmount)
                .keyboardType(.decimalPad)

            HStack {
                Button("Save") {
                    saveEditedEvent(for: event)
                }
                .buttonStyle(.borderedProminent)

                Button("Cancel") {
                    editingEventID = nil
                }
                .foregroundColor(.red)
            }
        }
    }

    // MARK: - Networking

    private func fetchUserEvents() {
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/events") else { return }

        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else { return }

            if let allEvents = try? JSONDecoder().decode([Event].self, from: data) {
                DispatchQueue.main.async {
                    self.events = allEvents.filter { $0.creatorEmail == userEmail }
                }
            }
        }.resume()
    }

    private func deleteEvent(id: String) {
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/deleteEvent/\(id)") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"

        URLSession.shared.dataTask(with: request) { _, _, error in
            guard error == nil else { return }

            DispatchQueue.main.async {
                self.events.removeAll { $0.id == id }
            }
        }.resume()
    }

    private func beginEditing(_ event: Event) {
        editingEventID = event.id
        editedTitle = event.title
        editedDescription = event.description
        editedAmount = event.amount.map(String.init) ?? ""
    }

    private func saveEditedEvent(for event: Event) {
        let updatedEvent = Event(
            id: event.id,
            title: editedTitle,
            description: editedDescription,
            isEmergency: event.isEmergency,
            amount: Int(editedAmount),
            creatorEmail: event.creatorEmail,
            createdAt: event.createdAt
        )

        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/updateEvent"),
              let body = try? JSONEncoder().encode(updatedEvent) else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { _, _, error in
            guard error == nil else { return }

            DispatchQueue.main.async {
                if let index = events.firstIndex(where: { $0.id == event.id }) {
                    events[index] = updatedEvent
                }
                editingEventID = nil
            }
        }.resume()
    }

    // MARK: - Helper

    private func convertToUserEvent(_ event: Event) -> UserEvent {
        let safeTitle = event.title
        let safeCreatedAt = parseDate(event.createdAt ?? "")
        let fullImageURL = getFullImageURL(from: event.imagePath ?? "")

        return UserEvent(
            name: safeTitle,
            imageName: nil,
            imageURL: fullImageURL?.absoluteString ?? "",
            eventType: .other(safeTitle, safeCreatedAt ?? Date()),
            date: safeCreatedAt
        )
    }

    private func parseDate(_ isoString: String) -> Date? {
        ISO8601DateFormatter().date(from: isoString)
    }
}
#Preview {
    MyEventsView()
}
