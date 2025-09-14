import SwiftUI

struct ChatListView: View {
    @StateObject var viewModel = ChatViewModel()
    let userEmail: String

    @Namespace private var animation
    @State private var selectedChat: Chat? = nil
    @State private var showDetail = false
    @GestureState private var dragOffset = CGSize.zero

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // Top Bar
                HStack {
                    Text("Chats")
                        .font(.title2.bold())
                        .padding(.leading)
                    Spacer()
                    NavigationLink(destination: NewChatView(currentUserEmail: userEmail)) {
                        Image(systemName: "plus")
                            .font(.title2)
                            .foregroundColor(.gray)
                            .padding(8) // invisible padding, doesn't show background
                            .contentShape(Rectangle()) // makes sure whole area is tappable
                    }
                    .padding(.trailing)
                }
                .padding(.top)

                // Chat List
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(viewModel.chats) { chat in
                            let isGroup = chat.isGroup ?? false
                            let title = isGroup ? (chat.groupName ?? "Group") : (chat.participants.first { $0 != userEmail } ?? "Unknown")

                            Button {
                                withAnimation(.easeInOut) {
                                    selectedChat = chat
                                    showDetail = true
                                }
                            } label: {
                                ChatCardView(title: title)
                                    .transition(.move(edge: .top).combined(with: .move(edge: .bottom)))
                                    .animation(.easeInOut(duration: 0.3), value: showDetail)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .background(Color.white.ignoresSafeArea())

            // Custom full-screen detail view with swipe back
            if showDetail, let selected = selectedChat {
                let isGroup = selected.isGroup ?? false
                let title = isGroup ? (selected.groupName ?? "Group") : (selected.participants.first { $0 != userEmail } ?? "Unknown")

                ChatDetailView(
                    viewModel: viewModel,
                    chat: selected,
                    otherUser: title,
                    onBack: {
                        withAnimation(.easeInOut) {
                            showDetail = false
                            selectedChat = nil
                        }
                    }
                )
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .offset(x: dragOffset.width)
                .gesture(
                    DragGesture()
                        .updating($dragOffset) { value, state, _ in
                            if value.translation.width > 0 {
                                state = value.translation
                            }
                        }
                        .onEnded { value in
                            if value.translation.width > 100 {
                                withAnimation(.easeInOut) {
                                    showDetail = false
                                    selectedChat = nil
                                }
                            }
                        }
                )
                .zIndex(1)
            }
        }
        .onAppear {
            viewModel.currentUserEmail = userEmail
            viewModel.loadChats()
        }
    }
}

struct ChatCardView: View {
    let title: String

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 40, height: 40)

                    Text(String(title.prefix(1)).uppercased())
                        .foregroundColor(.primary)
                        .font(.system(size: 18, weight: .bold))
                }

                Text(title.capitalized)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)

                Spacer()
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)

            Divider()
                .frame(height: 1)
                .background(Color.gray.opacity(0.3))
        }
        .background(Color.white)
    }
}
