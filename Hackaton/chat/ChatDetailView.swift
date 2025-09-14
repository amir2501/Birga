import SwiftUI
import PhotosUI

struct ChatDetailView: View {
    @ObservedObject var viewModel: ChatViewModel
    let chat: Chat
    let otherUser: String
    @State private var newMessage = ""
    @Environment(\.colorScheme) var colorScheme
    @State private var refreshTimer: Timer?
    let onBack: () -> Void
    @State private var selectedImage: PhotosPickerItem? = nil
    @State private var isUploadingImage = false

    @State private var selectedUserEmail: String? = nil
    @State private var showUserSheet = false
    @State private var showBottomSheet = false

    var body: some View {
        VStack(spacing: 0) {
            // Custom header
            HStack {
                Button(action: {
                    onBack()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title2.bold())
                        .padding(10)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }

                Spacer()

                NavigationLink(destination: ChatHeaderDetailView(chat: chat)) {
                    Text(chat.isGroup == true ? (chat.groupName ?? "Group") : otherUser.capitalized)
                        .font(.headline.bold())
                        .foregroundColor(.primary)
                }

                Spacer()
                Spacer().frame(width: 40)
            }
            .padding()
            .background(.ultraThinMaterial)

            if isUploadingImage {
                ProgressView("Uploading Image...")
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
            }

            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(chat.messages) { msg in
                            messageView(msg: msg)
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.chats) { _ in
                    scrollToBottom(proxy)
                }
            }

            Divider()

            // Input area
            HStack(spacing: 12) {
                PhotosPicker(selection: $selectedImage, matching: .images) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 22))
                        .padding(8)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
                .onChange(of: selectedImage) { newItem in
                    Task {
                        await sendSelectedImage(newItem)
                    }
                }

                TextField("Message...", text: $newMessage)
                    .padding(12)
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)

                Button(action: {
                    sendTextMessage()
                }) {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 20, weight: .bold))
                        .padding(14)
                        .background(Color.blue.opacity(0.8))
                        .clipShape(Circle())
                        .foregroundColor(.white)
                }
            }
            .padding()
        }
        .background(Color(.systemBackground).ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .onAppear {
            selectedUserEmail = nil
            startAutoRefresh()
        }
        .onDisappear {
            selectedUserEmail = nil 
            stopAutoRefresh()
        }
        .sheet(isPresented: $showUserSheet) {
            if let email = selectedUserEmail {
                let initial = String(email.prefix(1)).uppercased()
                let color = colorForEmail(email)
                UserProfileSheet(email: email, avatarColor: color, avatarInitial: initial)
            }
        }
        .sheet(isPresented: $showBottomSheet) {
            if chat.isGroup == true {
                NavigationView {
                    List(chat.participants, id: \.self) { email in
                        let initial = String(email.prefix(1)).uppercased()
                        let color = colorForEmail(email)
                        Button {
                            selectedUserEmail = email
                            showUserSheet = true
                            showBottomSheet = false
                        } label: {
                            HStack {
                                Circle()
                                    .fill(color)
                                    .frame(width: 32, height: 32)
                                    .overlay(Text(initial).foregroundColor(.white).bold())
                                Text(email.components(separatedBy: "@").first?.capitalized ?? email)
                            }
                        }
                    }
                    .navigationTitle("Group Members")
                    .navigationBarTitleDisplayMode(.inline)
                }
            } else {
                if let email = chat.participants.first(where: { $0 != viewModel.currentUserEmail }) {
                    let initial = String(email.prefix(1)).uppercased()
                    let color = colorForEmail(email)
                    UserProfileSheet(email: email, avatarColor: color, avatarInitial: initial)
                }
            }
        }
    }

    private func sendTextMessage() {
        guard !newMessage.isEmpty else { return }
        if chat.isGroup == true {
            viewModel.sendGroupMessage(to: chat.chatId, message: newMessage)
        } else if let to = chat.participants.first(where: { $0 != viewModel.currentUserEmail }) {
            viewModel.sendMessage(to: to, message: newMessage)
        }
        newMessage = ""
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let lastMsg = chat.messages.last {
                proxy.scrollTo(lastMsg.id, anchor: .bottom)
            }
        }
    }

    @ViewBuilder
    private func messageView(msg: Message) -> some View {
        let isCurrentUser = msg.from == viewModel.currentUserEmail
        let senderInitial = msg.from.prefix(1).uppercased()
        let senderColor = colorForEmail(msg.from)
        let senderName = msg.from.components(separatedBy: "@").first ?? msg.from

        HStack(alignment: .bottom, spacing: 8) {
            if !isCurrentUser {
                VStack {
                    Button(action: {
                        selectedUserEmail = msg.from
                        showUserSheet = true
                    }) {
                        Circle()
                            .fill(senderColor)
                            .frame(width: 36, height: 36)
                            .overlay(Text(senderInitial).foregroundColor(.white).bold())
                    }

                    if chat.isGroup == true {
                        Text(senderName)
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            } else {
                Spacer(minLength: 40)
            }

            VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 8) {
                if let text = msg.message {
                    Text(text)
                        .padding(12)
                        .background(isCurrentUser ? Color.blue.opacity(0.85) : Color.gray.opacity(0.15))
                        .foregroundColor(isCurrentUser ? .white : .primary)
                        .cornerRadius(16)
                        .frame(maxWidth: UIScreen.main.bounds.width * 0.7, alignment: isCurrentUser ? .trailing : .leading)
                }

                if let imagePath = msg.imagePath,
                   let url = URL(string: "\(viewModel.baseURL)\(imagePath)") {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: UIScreen.main.bounds.width * 0.7)
                                .cornerRadius(12)
                        case .failure:
                            Image(systemName: "xmark.octagon")
                                .foregroundColor(.red)
                                .onAppear {
                                    logImageError(url)
                                }
                        @unknown default:
                            EmptyView()
                        }
                    }
                }
            }

            if isCurrentUser {
                Spacer(minLength: 8)
            }
        }
        .padding(.horizontal)
        .frame(maxWidth: .infinity, alignment: isCurrentUser ? .trailing : .leading)
        .id(msg.id)
    }

    private func logImageError(_ url: URL) {
        print("❌ Failed to load image from \(url)")
    }

    private func colorForEmail(_ email: String) -> Color {
        let hash = abs(email.hashValue)
        let colors: [Color] = [.red, .blue, .green, .orange, .purple, .pink, .teal, .indigo, .brown]
        return colors[hash % colors.count]
    }

    private func startAutoRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            viewModel.loadChats()
        }
    }

    private func stopAutoRefresh() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    private func sendSelectedImage(_ newItem: PhotosPickerItem?) async {
        guard let item = newItem,
              let data = try? await item.loadTransferable(type: Data.self),
              let uiImage = UIImage(data: data) else {
            print("❌ Failed to load selected image data")
            return
        }

        isUploadingImage = true

        if chat.isGroup == true {
            await viewModel.sendGroupImage(chatId: chat.chatId, image: uiImage)
        } else if let to = chat.participants.first(where: { $0 != viewModel.currentUserEmail }) {
            await viewModel.sendImage(to: to, chatId: chat.chatId, image: uiImage)
        }

        isUploadingImage = false
    }
}


