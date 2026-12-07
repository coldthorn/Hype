//
//  CreateEventView.swift
//  Hype
//
//  Created by Cato Mayberry on 12/6/26.
//

import SwiftUI

struct CreateEventView: View {
    @Environment(\.dismiss) private var dismiss
    var onCreated: (() async -> Void)? = nil

    @State private var title = ""
    @State private var description = ""
    @State private var location = ""
    @State private var startTime = Date().addingTimeInterval(3600)
    @State private var category = "Music"
    @State private var isPosting = false
    @State private var errorMessage: String?

    private let categories = ["Music", "Career", "Sports", "Food", "Greek Life", "Other"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Event Details") {
                    TextField("Event title", text: $title)
                    if title.isEmpty {
                        Text("Required").font(.caption).foregroundColor(.secondary)
                    }
                    TextField("Description (optional)", text: $description, axis: .vertical)
                        .lineLimit(2...4)
                }
                Section("When & Where") {
                    DatePicker("Start time", selection: $startTime, displayedComponents: [.date, .hourAndMinute])
                    TextField("Location", text: $location)
                    if location.isEmpty {
                        Text("Required").font(.caption).foregroundColor(.secondary)
                    }
                }
                Section("Category") {
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { Text($0) }
                    }
                }
                if let errorMessage {
                    Section {
                        Text(errorMessage).foregroundColor(.red).font(.caption)
                    }
                }
            }
            .navigationTitle("Create Event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isPosting {
                        ProgressView()
                    } else {
                        Button("Post") { Task { await post() } }
                            .disabled(title.isEmpty || location.isEmpty)
                    }
                }
            }
        }
    }

    private func post() async {
        isPosting = true
        errorMessage = nil
        let payload = APIClient.CreateEventPayload(
            title: title,
            description: description.isEmpty ? nil : description,
            location: location,
            startTime: startTime,
            category: category,
            imageUrl: nil
        )
        do {
            try await APIClient.shared.ensureLoggedIn()
            _ = try await APIClient.shared.createEvent(payload)
            await onCreated?()
            dismiss()
        } catch {
            errorMessage = "Failed to post: \(error.localizedDescription)"
        }
        isPosting = false
    }
}

#Preview {
    CreateEventView()
}
