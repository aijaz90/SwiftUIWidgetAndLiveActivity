//
//  PrayerTimesModels.swift
//  MyPool
//
//  Codable models for the PrayerSettings API, shared by the app and the widget extension.
//

import Foundation

struct PrayerTimesEnvelope: Decodable {
    let data: PrayerTimesResponse
}

struct PrayerTimesResponse: Decodable {
    let success: Bool
    let message: String
    let data: PrayerTimesDay
}

struct PrayerTimesDay: Codable, Equatable {
    let date: String
    let islamicDate: IslamicDate
    let fajr: PrayerTime
    let shurooq: PrayerTime
    let dhuhr: PrayerTime
    let asr: PrayerTime
    let maghrib: PrayerTime
    let isha: PrayerTime
    let firstJummah: JummahTime
    let secondJummah: JummahTime
}

struct IslamicDate: Codable, Equatable {
    let day: Int
    let month: Int
    let monthName: String
    let monthNameArabic: String
    let year: Int
    let display: String
    let displayArabic: String
}

struct PrayerTime: Codable, Equatable {
    let startTime: String
    let iqamaTime: String
    let audioUrl: String?
    let isJummahPrayer: Bool
}

struct JummahTime: Codable, Equatable {
    let iqamaTime: String
    let audioUrl: String?
    let isJummahPrayer: Bool
}

/// A single row shown in the app and widget: a prayer name with its start / iqama times.
struct PrayerEntry: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let symbolName: String
    let startTime: String?
    let iqamaTime: String

    /// Minutes since midnight for the time used to decide "next up" — iqama when there is no
    /// separate start time (e.g. Jummah), otherwise the start (adhan) time.
    var sortMinutes: Int {
        PrayerEntry.minutes(from: startTime ?? iqamaTime)
    }

    static func minutes(from hhmm: String) -> Int {
        let parts = hhmm.split(separator: ":")
        guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]) else { return 0 }
        return h * 60 + m
    }
}

extension PrayerTimesDay {
    /// The five daily prayers plus Shurooq (sunrise), in chronological order.
    var orderedPrayers: [PrayerEntry] {
        [
            PrayerEntry(id: "fajr", name: "Fajr", symbolName: "moon.stars.fill", startTime: fajr.startTime, iqamaTime: fajr.iqamaTime),
            PrayerEntry(id: "shurooq", name: "Shurooq", symbolName: "sunrise.fill", startTime: shurooq.startTime, iqamaTime: shurooq.iqamaTime),
            PrayerEntry(id: "dhuhr", name: "Dhuhr", symbolName: "sun.max.fill", startTime: dhuhr.startTime, iqamaTime: dhuhr.iqamaTime),
            PrayerEntry(id: "asr", name: "Asr", symbolName: "sun.haze.fill", startTime: asr.startTime, iqamaTime: asr.iqamaTime),
            PrayerEntry(id: "maghrib", name: "Maghrib", symbolName: "sunset.fill", startTime: maghrib.startTime, iqamaTime: maghrib.iqamaTime),
            PrayerEntry(id: "isha", name: "Isha", symbolName: "moon.zzz.fill", startTime: isha.startTime, iqamaTime: isha.iqamaTime),
        ]
    }

    /// Only the five prayers that count toward salah (excludes Shurooq), used where a compact
    /// "next prayer" view is wanted.
    var salahPrayers: [PrayerEntry] {
        orderedPrayers.filter { $0.id != "shurooq" }
    }

    /// The prayer whose start time is next relative to `now`, wrapping to Fajr after Isha.
    func nextPrayer(after now: Date = Date(), calendar: Calendar = .current) -> PrayerEntry? {
        let nowMinutes = calendar.component(.hour, from: now) * 60 + calendar.component(.minute, from: now)
        let prayers = salahPrayers
        if let next = prayers.first(where: { $0.sortMinutes > nowMinutes }) {
            return next
        }
        return prayers.first
    }

    /// The prayer currently "active" — the last one whose start time has passed today.
    func currentPrayer(at now: Date = Date(), calendar: Calendar = .current) -> PrayerEntry? {
        let nowMinutes = calendar.component(.hour, from: now) * 60 + calendar.component(.minute, from: now)
        return salahPrayers.last(where: { $0.sortMinutes <= nowMinutes })
    }
}

extension PrayerTimesDay {
    /// Sample data (shape of the real API response) used for widget placeholders and SwiftUI previews.
    static let preview = PrayerTimesDay(
        date: "2026-08-11",
        islamicDate: IslamicDate(day: 26, month: 2, monthName: "Safar", monthNameArabic: "صَفَر", year: 1448, display: "26 Safar 1448 AH", displayArabic: "٢٦ صَفَر ١٤٤٨ هـ"),
        fajr: PrayerTime(startTime: "04:54", iqamaTime: "05:16", audioUrl: nil, isJummahPrayer: false),
        shurooq: PrayerTime(startTime: "06:09", iqamaTime: "06:24", audioUrl: nil, isJummahPrayer: false),
        dhuhr: PrayerTime(startTime: "12:56", iqamaTime: "13:15", audioUrl: nil, isJummahPrayer: false),
        asr: PrayerTime(startTime: "16:20", iqamaTime: "16:40", audioUrl: nil, isJummahPrayer: false),
        maghrib: PrayerTime(startTime: "19:09", iqamaTime: "19:19", audioUrl: nil, isJummahPrayer: false),
        isha: PrayerTime(startTime: "20:39", iqamaTime: "20:59", audioUrl: nil, isJummahPrayer: false),
        firstJummah: JummahTime(iqamaTime: "13:10", audioUrl: nil, isJummahPrayer: true),
        secondJummah: JummahTime(iqamaTime: "14:20", audioUrl: nil, isJummahPrayer: true)
    )
}

extension PrayerEntry {
    /// Time remaining until this prayer's start (falling back to iqama when there's no
    /// separate start, e.g. Jummah), formatted as "1H 21M". Wraps past midnight so Isha → Fajr
    /// still counts down correctly.
    func remainingTimeString(from now: Date = Date(), calendar: Calendar = .current) -> String {
        let nowMinutes = calendar.component(.hour, from: now) * 60 + calendar.component(.minute, from: now)
        var diff = sortMinutes - nowMinutes
        if diff < 0 { diff += 24 * 60 }
        return "\(diff / 60)H \(diff % 60)M"
    }

    /// Renders "HH:mm" (24h, as returned by the API) into the user's preferred 12/24h clock format.
    func formattedTime(_ hhmm: String) -> String {
        guard let minutes = hhmm.split(separator: ":").last.flatMap({ Int($0) }),
              let hours = hhmm.split(separator: ":").first.flatMap({ Int($0) }) else {
            return hhmm
        }
        var components = DateComponents()
        components.hour = hours
        components.minute = minutes
        guard let date = Calendar.current.date(from: components) else { return hhmm }
        return PrayerEntry.timeFormatter.string(from: date)
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter
    }()
}
