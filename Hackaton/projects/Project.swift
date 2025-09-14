//
//  Project.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 6/15/25.
//
import SwiftUI

struct Project: Identifiable, Codable {
    var id: String
    var title: String
    var description: String
    var longDescription: String
    var imageName: String
    var targetAmount: Double
    var investedAmount: Double
}
