//
//  Event.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/14/25.
//
import SwiftUI

struct Event: Identifiable, Codable, Equatable {
    let id: String
    var title: String
    var description: String
    var isEmergency: Bool
    var amount: Int?
    var creatorEmail: String
    var createdAt: String?
    var imagePath: String?
}

