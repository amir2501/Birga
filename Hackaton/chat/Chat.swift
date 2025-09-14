//
//  Chat.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/24/25.
//
import SwiftUI
import Foundation

struct Chat: Identifiable, Codable, Equatable {
    var id: String { chatId }
    let chatId: String
    let isGroup: Bool?
    let groupName: String?
    let participants: [String]
    var messages: [Message]

    static func == (lhs: Chat, rhs: Chat) -> Bool {
        lhs.chatId == rhs.chatId && lhs.participants == rhs.participants && lhs.messages == rhs.messages
    }
}

struct Message: Identifiable, Codable, Equatable {
    let id = UUID()
    let from: String
    let message: String?
    let imagePath: String?
    let timestamp: String
}
