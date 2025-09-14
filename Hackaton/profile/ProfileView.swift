//
//  ProfileView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/16/25.
//
import SwiftUI
import PhotosUI

struct ProfileView: View {
    @AppStorage("isLoggedIn") private var isLoggedIn = true
    @AppStorage("userEmail") private var userEmail = ""
    @AppStorage("wishlistData") private var wishlistData: Data = Data()
    @AppStorage("selectedProfileImage") private var selectedProfileImage: String = ""

    @State private var user = User(email: "", money: 0)
    @State private var selectedItem: PhotosPickerItem?
    @State private var profileImage: Image? = nil

    @State private var wishlist: [WishlistItem] = []
    @State private var newTitle = ""
    @State private var newURL = ""

    @State private var editingItemID: UUID?
    @State private var editedTitle = ""
    @State private var editedURL = ""

    @State private var status = ""
    @State private var isStatusPanelOpen = false
    @State private var statusOptions = ["Available", "Busy", "Offline", "At the gym", "On vacation"]
    @Namespace private var statusAnim

    @State private var showCreateEvent = false
    @State private var selectedCategory = "woman"

    @State private var showAvatarSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    VStack(spacing: 12) {
                        profileImage?
                            .resizable()
                            .scaledToFit()
                            .frame(width: 140, height: 140)
                            .clipShape(Circle())
                            .shadow(radius: 4)

                        Text(userEmail)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(hexString: "#FFA238"))

                        Button {
                            showAvatarSheet = true
                        } label: {
                            Label("Choose Avatar", systemImage: "chevron.down")
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white)
                                .foregroundColor(Color(hexString: "#FFA238"))
                                .cornerRadius(10)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(Color(hexString: "#FFA238"), lineWidth: 1)
                                )
                        }
                        .padding(.horizontal)
                    }

                    statusSection

                    GeometryReader { geometry in
                        let buttonWidth = (geometry.size.width - 5 - 64) / 2 - 16

                        HStack(spacing: 5) {
                            NavigationLink(destination: MyEventsView()) {
                                Text("My Events")
                                    .frame(width: buttonWidth, height: 30)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Color(hexString: "#FFA238"))

                            NavigationLink(destination: MyWishlistView()) {
                                Text("My Wishlist")
                                    .frame(width: buttonWidth, height: 30)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(Color(hexString: "#FFA238"))
                        }
                        .padding(.horizontal, 16)
                    }
                    .frame(height: 50)
                }
                .padding()
            }
            .background(Color(hexString: "#FFF8E8"))
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                fetchProfile()
                loadWishlist()
                if !selectedProfileImage.isEmpty {
                    profileImage = Image(selectedProfileImage)
                }
            }
            .sheet(isPresented: $showAvatarSheet) {
                avatarSheet
            }
        }
    }

    private var statusSection: some View {
        VStack(spacing: 12) {
            Button {
                withAnimation(.spring()) {
                    isStatusPanelOpen.toggle()
                }
            } label: {
                HStack {
                    Text(status.isEmpty ? "What's your status?" : status)
                        .foregroundColor(status.isEmpty ? .gray : Color(hexString: "#FFA238"))
                    Spacer()
                    Image(systemName: isStatusPanelOpen ? "chevron.up" : "chevron.down")
                        .foregroundColor(Color(hexString: "#FFA238"))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color(hexString: "#FFA238"), lineWidth: 1)
                )
                .matchedGeometryEffect(id: "status", in: statusAnim)
            }

            if isStatusPanelOpen {
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(statusOptions, id: \.self) { option in
                            Button {
                                withAnimation(.spring()) {
                                    status = option
                                    isStatusPanelOpen = false
                                }
                            } label: {
                                HStack {
                                    Text(option)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    if option == status {
                                        Image(systemName: "checkmark")
                                            .foregroundColor(Color(hexString: "#FFA238"))
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        Divider()
                        TextField("Custom status...", text: $status)
                            .textFieldStyle(.roundedBorder)
                            .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
                .frame(height: 220)
                .background(Color.white)
                .cornerRadius(12)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(.horizontal)
    }

    private var avatarSheet: some View {
        VStack(spacing: 16) {
            Text("Select an Avatar")
                .font(.headline)
                .padding(.top)

            Picker("Category", selection: $selectedCategory) {
                Text("Woman").tag("woman")
                Text("Man").tag("man")
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                    let base = selectedCategory == "woman" ? "girl" : "man"
                    ForEach(1...10, id: \.self) { i in
                        let imageName = "\(base)\(i)"
                        Image(imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(selectedProfileImage == imageName ? Color.init(hexString: "#FFA238") : .clear, lineWidth: 3)
                            )
                            .onTapGesture {
                                selectedProfileImage = imageName
                                profileImage = Image(imageName)
                                showAvatarSheet = false
                            }
                    }
                }
                .padding()
            }

            Button("Cancel") {
                showAvatarSheet = false
            }
            .foregroundColor(.red)
            .padding(.bottom)
        }
        .presentationDetents([.medium, .large])
    }

    private func wishlistItemView(_ item: WishlistItem) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if editingItemID == item.id {
                TextField("Title", text: $editedTitle)
                    .textFieldStyle(.roundedBorder)
                TextField("URL", text: $editedURL)
                    .textFieldStyle(.roundedBorder)
                HStack {
                    Button("Save") {
                        saveEdits(for: item.id)
                    }
                    .buttonStyle(.borderedProminent)
                    Button("Cancel") {
                        editingItemID = nil
                    }
                    .foregroundColor(.gray)
                }
            } else {
                Text(item.title)
                    .font(.headline)
                Text(item.url)
                    .font(.subheadline)
                    .foregroundColor(.blue)
                HStack(spacing: 20) {
                    Button("Edit") {
                        editingItemID = item.id
                        editedTitle = item.title
                        editedURL = item.url
                    }
                    Button("Delete") {
                        deleteItem(id: item.id)
                    }
                    .foregroundColor(.red)
                }
                .font(.caption)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private func fetchProfile() {
        guard let url = URL(string: "https://media-storage-hackaton.onrender.com/profile?email=\(userEmail)&type=1") else { return }
        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else { return }
            if let profile = try? JSONDecoder().decode(User.self, from: data) {
                DispatchQueue.main.async {
                    self.user = profile
                }
            }
        }.resume()
    }

    private func saveWishlist() {
        if let encoded = try? JSONEncoder().encode(wishlist) {
            wishlistData = encoded
        }
    }

    private func loadWishlist() {
        if let decoded = try? JSONDecoder().decode([WishlistItem].self, from: wishlistData) {
            wishlist = decoded
        }
    }

    private func deleteItem(id: UUID) {
        wishlist.removeAll { $0.id == id }
        saveWishlist()
    }

    private func saveEdits(for id: UUID) {
        if let index = wishlist.firstIndex(where: { $0.id == id }) {
            wishlist[index].title = editedTitle
            wishlist[index].url = editedURL
            saveWishlist()
        }
        editingItemID = nil
    }
}

struct WishlistItem: Identifiable, Codable {
    let id: UUID
    var title: String
    var url: String

    init(id: UUID = UUID(), title: String, url: String) {
        self.id = id
        self.title = title
        self.url = url
    }
}

#Preview{
    ProfileView()
}

