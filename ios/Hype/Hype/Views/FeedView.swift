//
//  FeedView.swift
//  Hype
//
//  Created by Cato Mayberry on 12/6/26.
//

import SwiftUI

struct FeedView: View {
    @State private var selectedFilter = 0
    private let filters = ["For You", "Today", "This Week"]
    @State private var events: [Event] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var showCreateSheet = false
    @State private var searchQuery = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Filter", selection: $selectedFilter) {
                    ForEach(0..<filters.count, id: \.self) { i in
                        Text(filters[i]).tag(i)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)

                content
            }
            .navigationTitle("Hype")
            .searchable(text: $searchQuery, prompt: "Search events")
            .onChange(of: searchQuery) { _, _ in
                Task { await reload() }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showCreateSheet = true } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showCreateSheet) {
                CreateEventView(onCreated: { await reload() })
            }
            .task { await reload() }
            .refreshable { await reload() }
        }
    }

    @ViewBuilder
    private var content: some View {
        if isLoading {
            ProgressView("Loading events...")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let errorMessage {
            ContentUnavailableView {
                Label("Couldn't load events", systemImage: "wifi.exclamationmark")
            } description: {
                Text(errorMessage)
            } actions: {
                Button("Try Again") { Task { await reload() } }
            }
        } else if events.isEmpty {
            ContentUnavailableView(
                searchQuery.isEmpty ? "Nothing happening this week" : "No events match \"\(searchQuery)\"",
                systemImage: "calendar.badge.exclamationmark",
                description: Text(
                    searchQuery.isEmpty
                    ? "Pull to refresh, or create an event yourself."
                    : "Try a different search term."
                )
            )
        } else {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(events) { event in
                        EventCardView(event: event, onRSVPChanged: { await reload() })
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
        }
    }

    private func reload() async {
        isLoading = events.isEmpty
        errorMessage = nil
        do {
            try await APIClient.shared.ensureLoggedIn()
            events = try await APIClient.shared.fetchEvents(
                search: searchQuery.isEmpty ? nil : searchQuery
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    FeedView()
}
