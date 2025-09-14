//
//  EditEventView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/14/25.
//


import SwiftUI

struct EditEventView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var description: String
    @State private var amount: String
    @State private var isEmergency: Bool

    let event: Event

    init(event: Event) {
        print("[EditEventView] Initializing with event: \(event.id) - \(event.title)")
        self.event = event
        _title = State(initialValue: event.title)
        _description = State(initialValue: event.description)
        _amount = State(initialValue: event.amount != nil ? String(event.amount!) : "")
        _isEmergency = State(initialValue: event.isEmergency)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Details")) {
                    TextField("Title", text: $title)
                    TextField("Description", text: $description)
                    TextField("Amount", text: $amount)
                        .keyboardType(.numberPad)
                    Toggle("Emergency", isOn: $isEmergency)
                }
            }
            .navigationTitle("Edit Event")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        updateEvent()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            print("[EditEventView] onAppear - Current State: title=\(title), description=\(description), amount=\(amount), isEmergency=\(isEmergency)")
        }
    }
    

    private func updateEvent() {
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/events/\(event.id)") else {
            print("[EditEventView] Invalid URL for updating event.")
            return
        }

        var updatedPayload: [String: Any] = [
            "title": title,
            "description": description,
            "isEmergency": isEmergency
        ]

        if let amountInt = Int(amount) {
            updatedPayload["amount"] = amountInt
        }

        print("[EditEventView] Updating event \(event.id) with payload: \(updatedPayload)")

        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: updatedPayload)

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let httpResponse = response as? HTTPURLResponse {
                print("[EditEventView] Update response status code: \(httpResponse.statusCode)")
            }
            if let error = error {
                print("[EditEventView] Failed to update event: \(error.localizedDescription)")
                return
            }
            DispatchQueue.main.async {
                print("[EditEventView] Successfully updated event \(event.id)")
                dismiss()
            }
        }.resume()
    }
}
