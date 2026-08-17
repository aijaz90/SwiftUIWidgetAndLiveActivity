//
//  MyPoolWidgetBundle.swift
//  MyPoolWidgetExtension
//

import WidgetKit
import SwiftUI

@main
struct MyPoolWidgetBundle: WidgetBundle {
    var body: some Widget {
        PrayerTimesWidget()
        PrayerLiveActivity()
    }
}

struct PrayerTimesWidget: Widget {
    let kind: String = "PrayerTimesWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PrayerTimelineProvider()) { entry in
            PrayerWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Prayer Times")
        .description("Shows the next prayer's start and iqama time.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .systemExtraLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline,
        ])
    }
}

#Preview(as: .systemSmall) {
    PrayerTimesWidget()
} timeline: {
    PrayerWidgetEntry(date: .now, day: .preview, errorMessage: nil)
}

#Preview(as: .systemMedium) {
    PrayerTimesWidget()
} timeline: {
    PrayerWidgetEntry(date: .now, day: .preview, errorMessage: nil)
}

#Preview(as: .systemLarge) {
    PrayerTimesWidget()
} timeline: {
    PrayerWidgetEntry(date: .now, day: .preview, errorMessage: nil)
}

#Preview(as: .systemExtraLarge) {
    PrayerTimesWidget()
} timeline: {
    PrayerWidgetEntry(date: .now, day: .preview, errorMessage: nil)
}

#Preview(as: .accessoryRectangular) {
    PrayerTimesWidget()
} timeline: {
    PrayerWidgetEntry(date: .now, day: .preview, errorMessage: nil)
}

#Preview(as: .accessoryCircular) {
    PrayerTimesWidget()
} timeline: {
    PrayerWidgetEntry(date: .now, day: .preview, errorMessage: nil)
}

#Preview(as: .accessoryInline) {
    PrayerTimesWidget()
} timeline: {
    PrayerWidgetEntry(date: .now, day: .preview, errorMessage: nil)
}
