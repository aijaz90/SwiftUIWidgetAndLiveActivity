//
//  PrayerTimesService.swift
//  MyPool
//
//  Networking for the free MMS PrayerSettings API.
//

import Foundation

enum PrayerTimesServiceError: Error {
    case invalidResponse
    case decodingFailed
}

enum PrayerTimesService {
    static let todayURL = URL(string: "https://mmsapiapp-dev.azurewebsites.net/api/PrayerSettings/today")!

    static func fetchToday() async throws -> PrayerTimesDay {
        var request = URLRequest(url: todayURL)
        request.setValue("*/*", forHTTPHeaderField: "accept")
        request.cachePolicy = .reloadIgnoringLocalCacheData

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw PrayerTimesServiceError.invalidResponse
        }

        do {
            let decoded = try JSONDecoder().decode(PrayerTimesEnvelope.self, from: data)
            return decoded.data.data
        } catch {
            throw PrayerTimesServiceError.decodingFailed
        }
    }
}
