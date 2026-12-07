//
//  Event.swift
//  Hype
//
//  Created by Cato Mayberry on 12/6/26.
//


import Foundation
import SwiftUI

struct Event: Identifiable, Codable {
    let id: Int
    let title: String
    let description: String?
    let location: String
    let startTime: Date
    let category: String
    let imageUrl: String?
    let rsvpCount: Int

    enum CodingKeys: String, CodingKey {
        case id, title, description, location, category
        case startTime = "start_time"
        case imageUrl = "image_url"
        case rsvpCount = "rsvp_count"
    }

    var categoryIcon: String {
        switch category.lowercased() {
        case "music": return "music.note"
        case "career": return "briefcase"
        case "sports": return "figure.soccer"
        case "food": return "fork.knife"
        default: return "calendar"
        }
    }

    var categoryGradient: [Color] {
        switch category.lowercased() {
        case "music": return [.purple, .blue]
        case "career": return [.orange, .red]
        case "sports": return [.green, .teal]
        case "food": return [.yellow, .orange]
        default: return [.gray, .secondary]
        }
    }
}
