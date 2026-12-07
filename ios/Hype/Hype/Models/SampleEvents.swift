//
//  SampleEvents.swift
//  Hype
//
//  Created by Cato Mayberry on 12/6/26.
//


import Foundation

extension Event {
    static let samples: [Event] = [
        Event(id: 1, title: "Spring Concert", description: "Annual show", location: "University Quad", startTime: Date().addingTimeInterval(3600 * 6), category: "Music", imageUrl: nil, rsvpCount: 247),
        Event(id: 2, title: "Resume Review", description: "Free pizza", location: "Student Union 204", startTime: Date().addingTimeInterval(3600 * 28), category: "Career", imageUrl: nil, rsvpCount: 89),
        Event(id: 3, title: "Soccer vs. State", description: "Home game", location: "Main Athletic Field", startTime: Date().addingTimeInterval(3600 * 48), category: "Sports", imageUrl: nil, rsvpCount: 152)
    ]
}
