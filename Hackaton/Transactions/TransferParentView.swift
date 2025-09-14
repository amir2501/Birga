import SwiftUI

func iconName(for category: String) -> String {
    switch category {
    case "Birthday": return "gift.fill"
    case "Emergency": return "exclamationmark.triangle.fill"
    case "Anniversary": return "heart.fill"
    default: return "creditcard"
    }
}

func emojiFor(category: String) -> String {
    switch category {
    case "Birthday": return "🎁"
    case "Emergency": return "🚨"
    case "Anniversary": return "💖"
    default: return "💸"
    }
}

struct TransferParentView: View {
    @AppStorage("userEmail") private var userEmail = ""
    @State private var userMoney = 0
    @State private var selectedUsers = ["Alice", "Bob", "Charlie"]

    let categories = ["Birthday", "Emergency", "Anniversary"]
    let themes = ["❤️ Love", "🎉 Friends", "🎁 Gift", "🌍 Support"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    BalanceSectionView(userMoney: userMoney)
                    SelectedUsersView(users: selectedUsers)
                    QuickActionsView(categories: categories)
                    ThemesView(themes: themes)
                    ManualTransferSection()
                }
                .padding()
            }
            .navigationTitle("Send Money")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                fetchUserBalance()
            }
        }
    }

    struct BalanceSectionView: View {
        let userMoney: Int

        var body: some View {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    BalanceCardView(balance: userMoney)
                    AddCardView()
                }
            }
        }
    }

    struct SelectedUsersView: View {
        let users: [String]

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Text("Selected Users")
                    .font(.headline)
                    .foregroundColor(.primary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(users, id: \.self) { user in
                            NavigationLink(destination: SendMoneyToUserView(recipientName: user)) {
                                VStack(spacing: 6) {
                                    Circle()
                                        .fill(Color.blue.opacity(0.2))
                                        .frame(width: 56, height: 56)
                                        .overlay(Text(user.prefix(1)).font(.headline).foregroundColor(.blue))
                                    Text(user)
                                        .font(.caption)
                                        .foregroundColor(.primary)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    struct ThemesView: View {
        let themes: [String]

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Text("Themes")
                    .font(.headline)
                    .foregroundColor(.primary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(themes, id: \.self) { theme in
                            NavigationLink(
                                destination: ThemedTransferView(
                                    title: theme,
                                    emoji: iconName(for: theme),
                                    themeColor: .orange
                                )
                            ) {
                                Text(theme)
                                    .font(.subheadline)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(Color.orange.opacity(0.15))
                                    .foregroundColor(.orange)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
            }
        }
    }

    struct ManualTransferSection: View {
        var body: some View {
            VStack(alignment: .leading, spacing: 12) {
                Text("Transfer via UzumBank")
                    .font(.headline)
                    .foregroundColor(.primary)

                TransferViewUzumBank()
                    .frame(minHeight: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(radius: 4)
            }
        }
    }

    struct QuickActionsView: View {
        let categories: [String]

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Text("Quick Actions")
                    .font(.headline)
                    .foregroundColor(.primary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(categories, id: \.self) { category in
                            let icon = iconName(for: category)
                            let emoji = emojiFor(category: category)

                            NavigationLink(
                                destination: ThemedTransferView(
                                    title: category,
                                    emoji: emoji,
                                    themeColor: .purple
                                )
                            ) {
                                VStack(spacing: 6) {
                                    Image(systemName: icon)
                                        .font(.title)
                                        .foregroundColor(.white)
                                    Text(category)
                                        .font(.caption2)
                                        .foregroundColor(.white)
                                }
                                .frame(width: 90, height: 90)
                                .background(Color.purple)
                                .cornerRadius(14)
                            }
                        }
                    }
                }
            }
        }
    }

    func fetchUserBalance() {
        guard !userEmail.isEmpty,
              let url = URL(string: "https://media-storage-hackaton.onrender.com/profile?email=\(userEmail)&type=1") else {
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data,
                  let user = try? JSONDecoder().decode(User.self, from: data) else {
                return
            }
            DispatchQueue.main.async {
                self.userMoney = user.money
            }
        }.resume()
    }
}

// MARK: - Add Card View
//
//struct AddCardView: View {
//    var body: some View {
//        VStack(spacing: 6) {
//            Image(systemName: "plus")
//                .font(.title)
//                .foregroundColor(.blue)
//            Text("Add Card")
//                .font(.caption)
//                .foregroundColor(.primary)
//        }
//        .frame(width: 180, height: 100)
//        .background(Color(.systemGray6))
//        .cornerRadius(12)
//        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 2)
//    }
//}


#Preview{
    TransferParentView()
}
