//
//  Event.swift
//  Hype
//
//  Created by Cato Mayberry on 12/4/26.
//

import Foundation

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
        case id
        case title
        case description
        case location
        case startTime = "start_time"
        case category
        case imageUrl = "image_url"
        case rsvpCount = "rsvp_count"
    }
}
