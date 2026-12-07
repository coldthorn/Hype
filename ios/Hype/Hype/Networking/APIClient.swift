//
//  APIClient.swift
//  Hype
//
//  Created by Cato Mayberry on 12/6/26.
//


import Foundation

final class APIClient {
    static let shared = APIClient()
    
    private let baseURL = "https://hype-api-hy2r.onrender.com"
    private let demoToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIzIiwiZXhwIjoxNzk3MjE3MjcwfQ.9phZsuejDg1OTShWn7H0cXIcdgRwvQ672UIYIWWwUzg"
    
    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        
        let withFractional = DateFormatter()
        withFractional.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSSSS"
        withFractional.timeZone = TimeZone(identifier: "UTC")
        withFractional.locale = Locale(identifier: "en_US_POSIX")
        
        let withoutFractional = DateFormatter()
        withoutFractional.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        withoutFractional.timeZone = TimeZone(identifier: "UTC")
        withoutFractional.locale = Locale(identifier: "en_US_POSIX")
        
        let isoWithZ = ISO8601DateFormatter()
        isoWithZ.formatOptions = [.withInternetDateTime]
        
        d.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let string = try container.decode(String.self)
            
            if let date = isoWithZ.date(from: string) { return date }
            if let date = withFractional.date(from: string) { return date }
            if let date = withoutFractional.date(from: string) { return date }
            
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unknown date format: \(string)"
            )
        }
        return d
    }()
    
    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()
    
    func fetchEvents(search: String? = nil) async throws -> [Event] {
        var urlString = "\(baseURL)/events"
        if let search, !search.isEmpty {
            let encoded = search.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? search
            urlString += "?search=\(encoded)"
        }
        guard let url = URL(string: urlString) else { throw APIError.badURL }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            try validate(response)
            return try decoder.decode([Event].self, from: data)
        } catch {
            throw mapError(error)
        }
    }
    
    
    struct CreateEventPayload: Encodable {
        let title: String
        let description: String?
        let location: String
        let startTime: Date
        let category: String
        let imageUrl: String?
        
        enum CodingKeys: String, CodingKey {
            case title, description, location, category
            case startTime = "start_time"
            case imageUrl = "image_url"
        }
    }
    
    func createEvent(_ payload: CreateEventPayload) async throws -> Event {
        guard let url = URL(string: "\(baseURL)/events") else { throw APIError.badURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(demoToken)", forHTTPHeaderField: "Authorization")
        request.httpBody = try encoder.encode(payload)
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            try validate(response)
            return try decoder.decode(Event.self, from: data)
        } catch {
            throw mapError(error)
        }
    }
    
    struct RSVPResult: Decodable {
        let message: String
        let rsvpCount: Int
        enum CodingKeys: String, CodingKey {
            case message
            case rsvpCount = "rsvp_count"
        }
    }
    
    func toggleRSVP(eventId: Int) async throws -> RSVPResult {
        guard let url = URL(string: "\(baseURL)/events/\(eventId)/rsvp") else { throw APIError.badURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(demoToken)", forHTTPHeaderField: "Authorization")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            try validate(response)
            return try decoder.decode(RSVPResult.self, from: data)
        } catch {
            throw mapError(error)
        }
    }
    
    private func validate(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { throw APIError.unknown }
        guard (200...299).contains(http.statusCode) else {
            throw APIError.server(status: http.statusCode)
        }
    }
    
    enum APIError: LocalizedError {
        case badURL, unknown, server(status: Int), offline, timeout, decoding
        
        var errorDescription: String? {
            switch self {
            case .badURL: return "Invalid request."
            case .unknown: return "Something went wrong. Try again."
            case .server(let code): return "Server error (\(code)). Try again shortly."
            case .offline: return "No internet connection. Check Wi-Fi and try again."
            case .timeout: return "Request timed out. The server may be waking up — try again in 30 seconds."
            case .decoding: return "Server sent unexpected data. Try again."
            }
        }
    }
    private func mapError(_ error: Error) -> APIError {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost:
                return .offline
            case .timedOut:
                return .timeout
            default:
                return .unknown
            }
        }
        if error is DecodingError {
            return .decoding
        }
        if let apiError = error as? APIError {
            return apiError
        }
        return .unknown
    }
}
