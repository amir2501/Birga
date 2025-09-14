import SwiftUI
import EventKit

struct UserEvent: Identifiable, Codable {
    let id: UUID
    let name: String
    let imageName: String?   // keep optional
    let imageURL: String
    let eventType: EventType
    let date: Date?

    init(id: UUID = UUID(), name: String, imageName: String? = nil, imageURL: String, eventType: EventType, date: Date? = nil) {
        self.id = id
        self.name = name
        self.imageName = imageName
        self.imageURL = imageURL
        self.eventType = eventType
        self.date = date
    }
}

enum EventType: Codable, Hashable {
    case emergency(String)
    case birthday(Date)
    case other(String, Date)

    private enum CodingKeys: String, CodingKey {
        case type, message, date, title
    }

    enum EventTypeName: String, Codable {
        case emergency, birthday, other
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(EventTypeName.self, forKey: .type)

        switch type {
        case .emergency:
            let message = try container.decode(String.self, forKey: .message)
            self = .emergency(message)
        case .birthday:
            let date = try container.decode(Date.self, forKey: .date)
            self = .birthday(date)
        case .other:
            let title = try container.decode(String.self, forKey: .title)
            let date = try container.decode(Date.self, forKey: .date)
            self = .other(title, date)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        switch self {
        case .emergency(let message):
            try container.encode(EventTypeName.emergency, forKey: .type)
            try container.encode(message, forKey: .message)
        case .birthday(let date):
            try container.encode(EventTypeName.birthday, forKey: .type)
            try container.encode(date, forKey: .date)
        case .other(let title, let date):
            try container.encode(EventTypeName.other, forKey: .type)
            try container.encode(title, forKey: .title)
            try container.encode(date, forKey: .date)
        }
    }
}

struct HomeView: View {
    
    
    @State private var selectedCategory: String? = nil
    @AppStorage("userEmail") private var userEmail = ""
    @State private var userMoney: Int = 0
    @State private var allEvents: [UserEvent] = []
    
    @State private var showMyEvents = false
    @State private var showMyWishlist = false

    var filteredEvents: [UserEvent] {
        guard let selected = selectedCategory else { return allEvents }
        return allEvents.filter {
            switch $0.eventType {
            case .emergency: return selected == "Emergency"
            case .birthday: return selected == "Birthday"
            case .other: return selected == "Other"
            }
        }
    }

    var body: some View {
        
        NavigationStack {
            VStack(spacing: 10) {
                
                // MARK: - Header
                HStack {
                    Menu {
                        Button("Create Event") { showMyEvents = true }
                        Button("Add Card") { showMyWishlist = true }
                    } label: {
                        HStack(spacing: 4) {
                            Text("Quick Actions")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.primary)

                            Image(systemName: "chevron.down")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
//                        .padding(.horizontal, 12)
//                        .padding(.vertical, 6)
                    }
                    
                    NavigationLink(destination: CreateEventView(), isActive: $showMyEvents) {
                        EmptyView()
                    }

                    NavigationLink(destination: AddCardView(), isActive: $showMyWishlist) {
                        EmptyView()
                    }
                    
                    Spacer()

                    NavigationLink(destination: ChatListView(userEmail: userEmail)) {
                        Image(systemName: "bubble.right")
                            .font(.system(size: 20))
                            .foregroundColor(.primary)
                            .padding(10)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top, 6)
                .background(.ultraThinMaterial)

                // MARK: - List containing BalanceCard and Event list
                List {
                    
                    Section {
                        BalanceCardView(balance: userMoney)
                            .listRowInsets(EdgeInsets())
                            .listRowSeparator(.hidden)
                    }

                    Section {
                        ForEach(filteredEvents) { event in
                            EventCard(event: event)
                                .background(
                                    NavigationLink("", destination: EventDetailView(event: event))
                                        .opacity(0)
                                )
                                .listRowSeparator(.hidden)
                        }
                    }
                }
                .listStyle(.plain)
                .background(Color(hexString: "#FFF8E8"))
                .scrollContentBackground(.hidden) // important

                // MARK: - Buttons outside the list (preserving style)
//                HStack(spacing: 16) {
//                    NavigationLink(destination: CreateEventView()) {
//                        Text("Create Event")
//                            .fontWeight(.semibold)
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                            .background(Color.blue)
//                            .foregroundColor(.white)
//                            .cornerRadius(12)
//                    }
//
//                    Button(action: {
//                        print("🃏 Add Card button tapped")
//                    }) {
//                        Text("Add Card")
//                            .fontWeight(.semibold)
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                            .background(Color.gray.opacity(0.2))
//                            .foregroundColor(.primary)
//                            .cornerRadius(12)
//                    }
//                }
//                .padding(.horizontal)
//                .padding(.bottom)
            }
            .navigationTitle("")
            .onAppear {
                fetchUserMoney()
                fetchEvents()
                UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                    if granted {
                        print("✅ Notifications granted")
                    } else {
                        print("❌ Notifications not granted or error: \(String(describing: error))")
                    }
                }
            }
        }
        
        .background(Color(hexString: "#FFF8E8")) // Light yellow) // <- this wraps the full screen
    }
    

    private func fetchUserMoney() {
        guard !userEmail.isEmpty,
              let url = URL(string: "https://media-storage-hackaton.onrender.com/profile?email=\(userEmail)&type=1") else {
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil,
                  let user = try? JSONDecoder().decode(User.self, from: data) else { return }
            DispatchQueue.main.async {
                self.userMoney = user.money
            }
        }.resume()
    }

    private func fetchEvents() {
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/events") else {
            print("❌ Invalid events URL")
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("❌ Failed to fetch events:", error)
                loadMockEvents()
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                print("🌐 HTTP Response Code: \(httpResponse.statusCode)")
            }

            if let data = data {
                do {
                    let rawString = String(data: data, encoding: .utf8) ?? "Unable to convert data to string"
                    print("📥 Raw JSON response:\n\(rawString)")

                    let decoded = try JSONDecoder().decode([ServerEvent].self, from: data)
                    print("✅ Decoded \(decoded.count) events")

                    let events = decoded.map { serverEvent in
                        let defaultBaseURL = "https://amir2501.github.io/media-storage-for-connect/hackaton/"
                        let backendBaseURL = "https://media-storage-hackaton.onrender.com"

                        let isDefault = serverEvent.imagePath.contains("/default_events/")

                        let finalImageURL = isDefault
                            ? defaultBaseURL + (serverEvent.imagePath as NSString).lastPathComponent
                            : "\(backendBaseURL)\(serverEvent.imagePath)"

                        return UserEvent(
                            name: serverEvent.title,
                            imageURL: finalImageURL,
                            eventType: serverEvent.isEmergency ? EventType.emergency(serverEvent.description) :
                                (serverEvent.title.lowercased().contains("birthday") ?
                                 EventType.birthday(Date()) :
                                 EventType.other(serverEvent.description, Date())),
                            date: nil
                        )
                    }

                    DispatchQueue.main.async {
                        self.allEvents = events
                        print("✅ allEvents updated with \(events.count) items")
                    }
                } catch {
                    print("❌ Decoding error:", error)
                    loadMockEvents()
                }
            } else {
                print("❌ No data received from events endpoint.")
                loadMockEvents()
            }
        }.resume()
    }

    private func loadMockEvents() {
        DispatchQueue.main.async {
            self.allEvents = [
                UserEvent(name: "Help Needed", imageURL: "https://amir2501.github.io/media-storage-for-connect/hackaton/emergancy.jpeg", eventType: EventType.emergency("Medical Emergency")),
                UserEvent(name: "Flood Relief", imageURL: "https://amir2501.github.io/media-storage-for-connect/hackaton/food-donation.jpeg", eventType: EventType.emergency("Flood in area")),
                UserEvent(name: "Alice", imageURL: "https://amir2501.github.io/media-storage-for-connect/hackaton/birthday.jpg", eventType: EventType.birthday(Date())),
                UserEvent(name: "Bob's Work Anniversary", imageURL: "https://amir2501.github.io/media-storage-for-connect/hackaton/birthday.jpg", eventType: EventType.other("3rd Work Anniversary", Date())),
                UserEvent(name: "Community Meetup", imageURL: "https://amir2501.github.io/media-storage-for-connect/hackaton/birthday.jpg", eventType: EventType.other("Local Meetup", Date()))
            ]
        }
    }

    struct ServerEvent: Codable {
        let id: String
        let title: String
        let description: String
        let amount: Int?
        let isEmergency: Bool
        let imagePath: String   // ✅ corrected
        let creatorEmail: String
        let createdAt: String
    }
    
    
}
    
//
//#Preview {
//    HomeView()
//}

// MARK: - Balance Card View

struct BalanceCardView: View {
    var balance: Int

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(colors: [Color(hexString: "#FFA238"), Color(hexString: "#FF8C00")],
                                   startPoint: .topLeading,
                                   endPoint: .bottomTrailing)
                )
                .frame(height: 220)
                .padding(.horizontal)
                .shadow(radius: 6)

            VStack(alignment: .leading, spacing: 16) {
                Text("My Balance")
                    .font(.headline)
                    .foregroundColor(.white)

                Text("$\(balance)")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)

                Spacer()

                Text("**** **** **** \(Int.random(in: 1000...9999))")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.85))

                HStack {
                    Text("VIRTUAL CARD")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                    Spacer()
                    Text("VALID THRU 12/29")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding(.horizontal, 30)
            .padding(.vertical, 24)
        }
    }
}

// MARK: - Event Card
struct EventCard: View {
    let event: UserEvent
    @AppStorage("userEmail") private var userEmail = ""
    @State private var isExpanded = false
    @State private var amount = ""

    var body: some View {
        let textColor = Color(hexString: "#342F23")

        VStack(alignment: .leading, spacing: 12) {
            imageView
                .cornerRadius(12)

            Text(event.name)
                .font(.headline)
                .foregroundColor(textColor)

            switch event.eventType {
            case .emergency(let message):
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.red) // keep red for urgency

                transferButton

            case .birthday(let date):
                Text("Birthday: \(formattedDate(date))")
                    .font(.subheadline)
                    .foregroundColor(textColor)

                HStack {
                    Button("Add to Calendar") {
                        addToCalendar(title: event.name, date: date)
                    }
                    .tint(Color(hexString: "#FFA238"))

                    Spacer()
                    transferButton
                }
                .buttonStyle(.bordered)

            case .other(let title, let date):
                Text("\(title): \(formattedDate(date))")
                    .font(.subheadline)
                    .foregroundColor(textColor)

                HStack {
                    Button("Add to Calendar") {
                        addToCalendar(title: title, date: date)
                    }
                    .tint(Color(hexString: "#FFA238"))

                    Spacer()
                    transferButton
                }
                .buttonStyle(.bordered)
            }

            if isExpanded {
                VStack(alignment: .leading, spacing: 8) {
                    TextField("Amount", text: $amount)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .foregroundColor(textColor)

                    Button("Send") {
                        sendInvestment()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(hexString: "#FFA238"))
                }
            }
        }
        .padding()
        .background(Color(hexString: "#FFF8E8"))
        .cornerRadius(12)
        .shadow(color: Color.primary.opacity(0.1), radius: 4, x: 0, y: 2)
        .padding(.vertical, 8)
    }

    private var imageView: some View {
        Group {
            if let imageName = event.imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipped()
            } else {
                AsyncImage(url: URL(string: event.imageURL)) { phase in
                    switch phase {
                    case .empty:
                        Color.gray.frame(height: 180)
                    case .success(let img):
                        img.resizable()
                            .scaledToFill()
                            .frame(height: 180)
                            .clipped()
                            .blur(radius: isBirthday ? 2 : 0)
                    case .failure:
                        Color.red.frame(height: 180)
                    @unknown default:
                        EmptyView()
                    }
                }
            }
        }
    }

    private var transferButton: some View {
        Button("Transfer Money") {
            withAnimation { isExpanded.toggle() }
        }
        .buttonStyle(.borderedProminent)
        .tint(Color(hexString: "#FFA238"))

    }

    private var isBirthday: Bool {
        if case .birthday = event.eventType { return true }
        if case .other = event.eventType { return true }
        return false
    }

    private func formattedDate(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        return fmt.string(from: date)
    }

    private func sendInvestment() {
        guard let value = Int(amount), !userEmail.isEmpty else {
            sendNotification(title: "Transfer Failed", body: "Invalid amount or user.")
            return
        }

        let payload: [String: Any] = ["email": userEmail, "amount": value]

        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/updateMoney?type=invest"),
              let httpBody = try? JSONSerialization.data(withJSONObject: payload) else {
            sendNotification(title: "Transfer Failed", body: "Could not prepare request.")
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = httpBody

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ Error:", error)
                    sendNotification(title: "Transfer Failed", body: "An error occurred.")
                    return
                }

                sendNotification(title: "Transaction Successful", body: "You transferred $\(value).")
                amount = ""
                isExpanded = false
            }
        }.resume()
    }

    private func addToCalendar(title: String, date: Date) {
        let store = EKEventStore()
        let status = EKEventStore.authorizationStatus(for: .event)

        switch status {
        case .notDetermined:
            store.requestAccess(to: .event) { granted, _ in
                if granted { saveEvent(store: store, title: title, date: date) }
            }
        case .authorized:
            saveEvent(store: store, title: title, date: date)
        default:
            break
        }
    }

    private func saveEvent(store: EKEventStore, title: String, date: Date) {
        let ekEvent = EKEvent(eventStore: store)
        ekEvent.title = title
        ekEvent.startDate = date
        ekEvent.endDate = date.addingTimeInterval(3600)
        ekEvent.calendar = store.defaultCalendarForNewEvents

        do {
            try store.save(ekEvent, span: .thisEvent)
            sendNotification(title: "Calendar Updated", body: "\"\(title)\" was added.")
        } catch {
            sendNotification(title: "Calendar Error", body: "Failed to add event.")
        }
    }
}
// MARK: - Preview

#Preview {
    HomeView()
}
