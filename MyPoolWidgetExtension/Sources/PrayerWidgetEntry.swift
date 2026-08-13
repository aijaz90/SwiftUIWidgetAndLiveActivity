//
//  PrayerWidgetEntry.swift
//  MyPoolWidgetExtension
//

import WidgetKit

struct PrayerWidgetEntry: TimelineEntry {
    let date: Date
    let day: PrayerTimesDay?
    let errorMessage: String?
}
