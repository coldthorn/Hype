import SwiftUI

struct MyEventsView: View {
    @State private var events: [Event] = []
    @State private var isLoading = true
    @State private var errorMessage: String?

    // Demo note: without per-user auth, "my events" = events with any RSVP.
    // In production, replace with GET /events/mine scoped to authenticated user.
    private var rsvpEvents: [Event] {
        events.filter { $0.rsvpCount > 0 }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView("Loading your events...")
                } else if let errorMessage {
                    ContentUnavailableView {
                        Label("Couldn't load events", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("Try Again") { Task { await reload() } }
                    }
                } else if rsvpEvents.isEmpty {
                    ContentUnavailableView(
                        "No RSVPs yet",
                        systemImage: "calendar.badge.plus",
                        description: Text("Events you RSVP to will appear here.")
                    )
                } else {
                    List {
                        ForEach(rsvpEvents) { event in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(event.title).font(.headline)
                                Text(event.location).font(.subheadline).foregroundColor(.secondary)
                                Text(event.startTime, style: .date).font(.caption).foregroundColor(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .navigationTitle("My Events")
            .task { await reload() }
            .refreshable { await reload() }
        }
    }

    private func reload() async {
        isLoading = true
        do {
            try await APIClient.shared.ensureLoggedIn()
            events = try await APIClient.shared.fetchMyEvents()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    MyEventsView()
}
