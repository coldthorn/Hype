//
//  FeedView.swift
//  Hype
//
//  Created by Cato Mayberry on 12/4/26.
//

import SwiftUI

struct FeedView: View {
    @State private var selectedFilter = 0
    private let filters = ["For You", "Today", "This Week"]
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Filter bar
                Picker("Filter", selection: $selectedFilter) {
                    ForEach(0..<filters.count, id: \.self) { index in
                        Text(filters[index]).tag(index)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical)
                
                
                // Event List
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(Event.samples) {event in
                            EventCardView(event: event)
                        }
                    }
                    .padding()
                }
                .background(Color(.systemGroupedBackground))
            }
            .navigationTitle("Hype")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        // Search Wired up day 3
                    }) {
                        Image(systemName: "magnifyingglass")
                    }
                }
            }
        }
    }
}

#Preview {
    FeedView()
}
