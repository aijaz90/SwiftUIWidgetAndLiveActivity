//
//  PrayerWidgetEntry.swift
//  MyPoolWidgetExtension
//

import WidgetKit

struct PrayerWidgetEntry: TimelineEntry {
    let date: Date
    let day: PrayerTimesDay?
    let errorMessage: String?
    let notification: NotificationLogEntry?

    init(date: Date, day: PrayerTimesDay?, errorMessage: String?, notification: NotificationLogEntry? = nil) {
        self.date = date
        self.day = day
        self.errorMessage = errorMessage
        self.notification = notification
    }
}
