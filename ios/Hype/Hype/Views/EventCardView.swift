//
//  EventCardView.swift
//  Hype
//
//  Created by Cato Mayberry on 12/6/26.
//


import SwiftUI

struct EventCardView: View {
    let event: Event
    var onRSVPChanged: (() async -> Void)? = nil

    @State private var isRSVPing = false
    @State private var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                LinearGradient(
                    colors: event.categoryGradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .frame(height: 140)
                .cornerRadius(10)

                Image(systemName: event.categoryIcon)
                    .font(.system(size: 48, weight: .light))
                    .foregroundColor(.white.opacity(0.85))
            }

            Text(event.title).font(.title3.bold()).lineLimit(1)

            HStack(spacing: 6) {
                Image(systemName: "calendar").font(.caption).foregroundColor(.secondary)
                Text(formattedDate).font(.subheadline).foregroundColor(.secondary)
            }
            HStack(spacing: 6) {
                Image(systemName: "mappin.and.ellipse").font(.caption).foregroundColor(.secondary)
                Text(event.location).font(.subheadline).foregroundColor(.secondary).lineLimit(1)
            }

            HStack {
                Text("Attending: \(event.rsvpCount)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    Task { await handleRSVP() }
                } label: {
                    if isRSVPing {
                        ProgressView().tint(.white)
                            .padding(.horizontal, 22).padding(.vertical, 9)
                            .background(Color.accentColor).clipShape(Capsule())
                    } else {
                        Text("RSVP")
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 22).padding(.vertical, 9)
                            .background(Color.accentColor).clipShape(Capsule())
                    }
                }
                .disabled(isRSVPing)
            }
            .padding(.top, 2)

            if let errorMessage {
                Text(errorMessage).font(.caption2).foregroundColor(.red)
            }
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }

    private func handleRSVP() async {
        isRSVPing = true
        errorMessage = nil
        do {
            _ = try await APIClient.shared.toggleRSVP(eventId: event.id)
            await onRSVPChanged?()
        } catch {
            errorMessage = "RSVP failed: \(error.localizedDescription)"
        }
        isRSVPing = false
    }

    private var formattedDate: String {
        let cal = Calendar.current
        let timeFmt = DateFormatter()
        timeFmt.dateFormat = "h:mm a"
        let timeStr = timeFmt.string(from: event.startTime)
        if cal.isDateInToday(event.startTime) {
            return "Tonight, \(timeStr)"
        } else if cal.isDateInTomorrow(event.startTime) {
            return "Tomorrow, \(timeStr)"
        } else {
            let df = DateFormatter()
            df.dateFormat = "EEE, MMM d"
            return "\(df.string(from: event.startTime)) at \(timeStr)"
        }
    }
}

#Preview {
    EventCardView(event: Event.samples[0])
        .padding()
        .background(Color(.systemGroupedBackground))
}
