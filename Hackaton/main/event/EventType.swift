//
//  EventType.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/17/25.
//
//import SwiftUI
//import Foundation
//
//struct UserEvent: Identifiable, Codable {
//    let id: UUID
//    let name: String
//    let imageName: String?
//    let imageURL: String
//    let eventType: EventType
//    let date: Date?
//
//    enum CodingKeys: String, CodingKey {
//        case id, name, imageName, imageURL, eventType, date
//    }
//
//    init(id: UUID = UUID(), name: String, imageName: String? = nil, imageURL: String, eventType: EventType, date: Date? = nil) {
//        self.id = id
//        self.name = name
//        self.imageName = imageName
//        self.imageURL = imageURL
//        self.eventType = eventType
//        self.date = date
//    }
//}
