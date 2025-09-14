//
//  MyWishlistView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/29/25.
//


import SwiftUI

struct MyWishlistView: View {
    @AppStorage("wishlistData") private var wishlistData: Data = Data()

    @State private var wishlist: [WishlistItem] = []
    @State private var newTitle = ""
    @State private var newURL = ""

    @State private var editingItemID: UUID?
    @State private var editedTitle = ""
    @State private var editedURL = ""

    var body: some View {
        List {
            Section(header: Text("Add to Wishlist").font(.headline)) {
                TextField("Title", text: $newTitle)
                TextField("URL", text: $newURL)

                Button("Add") {
                    guard !newTitle.isEmpty, !newURL.isEmpty else { return }
                    wishlist.append(WishlistItem(title: newTitle, url: newURL))
                    saveWishlist()
                    newTitle = ""
                    newURL = ""
                }
                .buttonStyle(.borderedProminent)
            }

            Section(header: Text("Wishlist")) {
                ForEach(wishlist) { item in
                    if editingItemID == item.id {
                        VStack {
                            TextField("Title", text: $editedTitle)
                            TextField("URL", text: $editedURL)
                            HStack {
                                Button("Save") { saveEdits(for: item.id) }
                                Button("Cancel") { editingItemID = nil }
                            }
                        }
                    } else {
                        VStack(alignment: .leading) {
                            Text(item.title)
                                .font(.headline)
                            Text(item.url)
                                .font(.subheadline)
                                .foregroundColor(.blue)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteItem(id: item.id)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: false) {
                            Button {
                                editingItemID = item.id
                                editedTitle = item.title
                                editedURL = item.url
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.blue)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("My Wishlist")
        .onAppear(perform: loadWishlist)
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

#Preview{
    MyWishlistView()
}
