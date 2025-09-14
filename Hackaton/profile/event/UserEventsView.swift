//
//  UserEventsView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/14/25.
//

import SwiftUI

struct UserEventsView: View {
    @AppStorage("userEmail") private var userEmail = ""
    @State private var events: [Event] = []
    @State private var selectedEvent: Event?
    @State private var isEditingEvent = false

    var body: some View {
        NavigationStack {
            VStack {
                Text("Events loaded: \(events.count)")
                    .font(.caption)
                    .foregroundColor(.gray)

                if events.isEmpty {
                    Text("No events created yet.")
                        .foregroundColor(.secondary)
                        .padding()
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 12) {
                            ForEach(events) { event in
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(event.title)
                                            .font(.headline)
                                        Spacer()
                                        Button(action: {
                                            print("[UserEventsView] Edit button tapped for event: \(event.id)")
                                            selectedEvent = event
                                            isEditingEvent = true
                                        }) {
                                            Image(systemName: "pencil.circle")
                                                .foregroundColor(.blue)
                                        }
                                    }
                                    Text(event.description)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)

                                    if let amount = event.amount {
                                        Text("Amount: $\(amount)")
                                            .font(.caption)
                                    }

                                    Text("Type: \(event.isEmergency ? "Emergency 🚨" : "Regular")")
                                        .font(.caption)
                                        .foregroundColor(event.isEmergency ? .red : .primary)
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(10)
                                .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 2)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("My Events")
            .onAppear {
                print("[UserEventsView] onAppear triggered. Fetching events for email: \(userEmail)")
                fetchUserEvents()
            }
            .onChange(of: events) { newEvents in
                print("[UserEventsView] events changed: now \(newEvents.count) items")
                logEventState()
            }
            .sheet(isPresented: $isEditingEvent) {
                if let eventToEdit = selectedEvent {
                    EditEventView(event: eventToEdit)
                }
            }
        }
    }

    private func fetchUserEvents() {
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/events") else {
            print("[UserEventsView] Invalid URL.")
            return
        }

        print("[UserEventsView] Sending request to \(url) for userEmail: \(userEmail)")

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("[UserEventsView] Request error: \(error.localizedDescription)")
                return
            }

            if let response = response as? HTTPURLResponse {
                print("[UserEventsView] Response status code: \(response.statusCode)")
            }

            guard let data = data else {
                print("[UserEventsView] No data received.")
                return
            }

            do {
                let allEvents = try JSONDecoder().decode([Event].self, from: data)
                print("[UserEventsView] Total events fetched: \(allEvents.count)")

                let filteredEvents = allEvents.filter { $0.creatorEmail == userEmail }
                print("[UserEventsView] Events after filtering by email '\(userEmail)': \(filteredEvents.count)")

                DispatchQueue.main.async {
                    self.events = filteredEvents
                    print("[UserEventsView] Events state updated with \(self.events.count) items")
                    logEventState()
                }
            } catch {
                print("[UserEventsView] JSON decoding error: \(error.localizedDescription)")
                if let dataString = String(data: data, encoding: .utf8) {
                    print("[UserEventsView] Raw data: \(dataString)")
                }
            }
        }.resume()
    }

    private func logEventState() {
        print("[UserEventsView] Current event count: \(events.count)")
        if events.isEmpty {
            print("[UserEventsView] No events found to display.")
        } else {
            for event in events {
                print("[UserEventsView] Event: \(event.id) - \(event.title)")
            }
        }
    }
}
