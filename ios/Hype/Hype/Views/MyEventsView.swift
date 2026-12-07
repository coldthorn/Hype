import SwiftUI

struct MyEventsView: View {
    // Using one sample event to show the list UI. Day 3 connects to API.
    @State private var myEvents: [Event] = Array(Event.samples.prefix(1))

    var body: some View {
        NavigationStack {
            Group {
                if myEvents.isEmpty {
                    ContentUnavailableView(
                        "No RSVPs yet",
                        systemImage: "calendar.badge.plus",
                        description: Text("Events you RSVP to will appear here.")
                    )
                } else {
                    List {
                        ForEach(myEvents) { event in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(event.title).font(.headline)
                                Text(event.location).font(.subheadline).foregroundColor(.secondary)
                                Text(event.startTime, style: .date).font(.caption).foregroundColor(.secondary)
                            }
                        }
                        .onDelete { indexSet in
                            myEvents.remove(atOffsets: indexSet)
                        }
                    }
                }
            }
            .navigationTitle("My Events")
        }
    }
}

#Preview { MyEventsView() }