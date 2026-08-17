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
    /// How likely this moment is to be the one worth surfacing in a Smart Stack — highest
    /// right at a prayer boundary, tapering off the further away the next prayer is.
    let relevance: TimelineEntryRelevance?

    init(
        date: Date,
        day: PrayerTimesDay?,
        errorMessage: String?,
        notification: NotificationLogEntry? = nil,
        relevance: TimelineEntryRelevance? = nil
    ) {
        self.date = date
        self.day = day
        self.errorMessage = errorMessage
        self.notification = notification
        self.relevance = relevance
    }
}
