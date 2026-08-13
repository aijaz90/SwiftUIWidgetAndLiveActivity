//
//  PrayerTimesCache.swift
//  MyPool
//

import Foundation

enum PrayerTimesCache {
    private static let dayKey = "cached_prayer_times_day"
    private static let fetchedAtKey = "cached_prayer_times_fetched_at"

    static func save(_ day: PrayerTimesDay, fetchedAt: Date = Date()) {
        guard let data = try? JSONEncoder().encode(day) else { return }
        AppGroup.userDefaults.set(data, forKey: dayKey)
        AppGroup.userDefaults.set(fetchedAt, forKey: fetchedAtKey)
    }

    static func load() -> (day: PrayerTimesDay, fetchedAt: Date)? {
        guard let data = AppGroup.userDefaults.data(forKey: dayKey),
              let day = try? JSONDecoder().decode(PrayerTimesDay.self, from: data) else {
            return nil
        }
        let fetchedAt = AppGroup.userDefaults.object(forKey: fetchedAtKey) as? Date ?? Date.distantPast
        return (day, fetchedAt)
    }

    /// True once the cached snapshot is from a previous calendar day and should not be trusted
    /// for "next prayer" calculations until a fresh fetch succeeds.
    static func isStale(fetchedAt: Date, calendar: Calendar = .current) -> Bool {
        !calendar.isDateInToday(fetchedAt)
    }
}
