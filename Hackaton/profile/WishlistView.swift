//
//  WishlistView.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/23/25.
//
import SwiftUI

struct WishlistView: View {
    @State private var items: [WishlistItem] = []
    @State private var title = ""
    @State private var url = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Add New Item Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Add New Item")
                            .font(.headline)

                        TextField("Title", text: $title)
                            .textFieldStyle(.roundedBorder)

                        TextField("URL (optional)", text: $url)
                            .textFieldStyle(.roundedBorder)

                        Button("Add") {
                            if !title.isEmpty {
                                items.append(WishlistItem(title: title, url: url))
                                title = ""
                                url = ""
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    // Wishlist Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("My Wishlist")
                            .font(.headline)

                        ForEach(items) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title)
                                    .font(.body)
                                    .foregroundColor(.primary)

                                if !item.url.isEmpty {
                                    Text(item.url)
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                        .underline()
                                        .onTapGesture {
                                            if let link = URL(string: item.url) {
                                                UIApplication.shared.open(link)
                                            }
                                        }
                                }
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(.ultraThinMaterial)
                            .cornerRadius(10)
                            .shadow(radius: 1)
                        }
                    }

                    Spacer(minLength: 30)
                }
                .padding()
            }
            .navigationTitle("Wishlist 🎁")
        }
    }
}
