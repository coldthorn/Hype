//
//  EventCardView.swift
//  Hype
//
//  Created by Cato Mayberry on 12/4/26.
//

import SwiftUI

struct EventCardView: View {
    let event: Event
    
    var body: some View {
        // PLaceholder for the event image
        Rectangle()
            .fill(Color.accentColor.opacity(0.2))
            .frame(height:140)
            .overlay(
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundColor(.accentColor)
            )
            .cornerRadius(10)
        
        Text(event.title)
            .font(.headline)
            .foregroundColor(.primary)
        
        HStack(spacing: 4) {
            Image(systemName: "mappin.and.ellipse")
                .foregroundColor(.secondary)
            Text(event.location)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        
        HStack {
            Text("Attending: \(event.rsvpCount)")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Button(action: {
                // RSVP action - wired up by Day 3
                print("RSVP tapped for \(event.title)")
            }) {
                Text("RSVP")
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.accentColor)
                    .cornerRadius(16)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.06), radius: 6, x:0, y:2)
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE, MMM d 'at' h:mm a"
        return formatter.string(from: event.startTime)
    }
}

#Preview {
    EventCardView(event: Event.samples[0])
        .padding()
        .background(Color(.systemGroupedBackground))
}
