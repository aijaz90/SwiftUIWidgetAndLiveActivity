//
//  PrayerActivityAttributes.swift
//  MyPool
//
//  Live Activity shown while a prayer's window is open (start → iqama).
//

import ActivityKit
import Foundation

struct PrayerActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var startTime: Date
        var iqamaTime: Date
    }

    var mosqueName: String
    var prayerName: String
}

extension PrayerActivityAttributes {
    static let preview = PrayerActivityAttributes(mosqueName: "Al-Noor Mosque", prayerName: "Fajr")
}

extension PrayerActivityAttributes.ContentState {
    static let justStarted = PrayerActivityAttributes.ContentState(
        startTime: .now,
        iqamaTime: .now.addingTimeInterval(20 * 60)
    )

    static let almostIqama = PrayerActivityAttributes.ContentState(
        startTime: .now.addingTimeInterval(-18 * 60),
        iqamaTime: .now.addingTimeInterval(2 * 60)
    )
}
