//
//  SampleEvents.swift
//  Hype
//
//  Created by Cato Mayberry on 12/4/26.
//

import Foundation

extension Event {
    static let samples: [Event] = [
        Event (id:1, title: "Spring Concert", description: "Annual spring concert featuring student bands", location: "University Quad", startTime: Date().addingTimeInterval(60*60*6), category: "Music", imageUrl: nil, rsvpCount: 247),
        Event (id: 2, title: "Free pizza & Resume Review's", description: "Bring your resume, get free pizza and feedback", location: "Student Union 204", startTime: Date().addingTimeInterval(60*60*28), category: "Career", imageUrl: nil, rsvpCount: 89),
        Event (id: 3, title: "Club Soccer vs. State", description: "Home game - come support the team", location: "Main Athletic Field", startTime: Date().addingTimeInterval(60*60*48), category: "Sports", imageUrl: nil, rsvpCount: 152)
    ]
}
