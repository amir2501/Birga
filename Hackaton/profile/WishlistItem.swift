//
//  WishlistItem.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/23/25.
//
import Foundation

//struct WishlistItem: Identifiable, Codable {
//    let id = UUID()
//    var title: String
//    var category: String
//}

struct TransactionItem: Identifiable {
    let id = UUID()
    let title: String
    let amount: Double
    let date: Date
}
