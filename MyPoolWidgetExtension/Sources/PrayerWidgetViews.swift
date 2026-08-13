//
//  PrayerWidgetViews.swift
//  MyPoolWidgetExtension
//
//  Modern mint / white gradient layouts for every widget family:
//  Home Screen (small, medium, large) and Lock Screen (circular, rectangular, inline).
//

import SwiftUI
import WidgetKit

struct PrayerWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PrayerWidgetEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallPrayerWidgetView(entry: entry)
        case .systemMedium:
            MediumPrayerWidgetView(entry: entry)
        case .systemLarge:
            LargePrayerWidgetView(entry: entry)
        case .accessoryCircular:
            CircularPrayerWidgetView(entry: entry)
        case .accessoryRectangular:
            RectangularPrayerWidgetView(entry: entry)
        case .accessoryInline:
            InlinePrayerWidgetView(entry: entry)
        default:
            SmallPrayerWidgetView(entry: entry)
        }
    }
}

// MARK: - Home Screen: Small

struct SmallPrayerWidgetView: View {
    let entry: PrayerWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let day = entry.day, let next = day.nextPrayer(after: entry.date) {
                Text("Next Prayer: \(next.name)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(PrayerTheme.deepText)

                Text(next.remainingTimeString(from: entry.date))
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundStyle(PrayerTheme.deepText)

                Spacer(minLength: 4)

                TimePill(title: "Start", value: next.formattedTime(next.startTime ?? next.iqamaTime))
                TimePill(title: "Iqama", value: next.formattedTime(next.iqamaTime))
            } else {
                UnavailableView(message: entry.errorMessage)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) { PrayerTheme.backgroundGradient }
    }
}

private struct TimePill: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white.opacity(0.85))
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(PrayerTheme.cardGradient, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

// MARK: - Home Screen: Medium

struct MediumPrayerWidgetView: View {
    let entry: PrayerWidgetEntry

    var body: some View {
        if let day = entry.day, let next = day.nextPrayer(after: entry.date) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Next Prayer: \(next.name)")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(PrayerTheme.deepText)

                    Text(next.remainingTimeString(from: entry.date))
                        .font(.system(size: 24, weight: .heavy, design: .rounded))
                        .foregroundStyle(PrayerTheme.deepText)

                    Text(day.islamicDate.display)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(PrayerTheme.mutedText)

                    Spacer(minLength: 0)

                    HStack(spacing: 8) {
                        TimePill(title: "Start", value: next.formattedTime(next.startTime ?? next.iqamaTime))
                        TimePill(title: "Iqama", value: next.formattedTime(next.iqamaTime))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading, spacing: 6) {
                    ForEach(upcoming(after: next, in: day)) { prayer in
                        UpcomingRow(prayer: prayer)
                    }
                }
                .frame(width: 132)
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .containerBackground(for: .widget) { PrayerTheme.backgroundGradient }
        } else {
            UnavailableView(message: entry.errorMessage)
                .padding(16)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .containerBackground(for: .widget) { PrayerTheme.backgroundGradient }
        }
    }

    private func upcoming(after current: PrayerEntry, in day: PrayerTimesDay) -> [PrayerEntry] {
        let all = day.orderedPrayers
        guard let index = all.firstIndex(where: { $0.id == current.id }) else { return [] }
        let rest = Array(all[(index + 1)...])
        return Array((rest.isEmpty ? all : rest).prefix(3))
    }
}

private struct UpcomingRow: View {
    let prayer: PrayerEntry

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: prayer.symbolName)
                .font(.system(size: 10))
                .foregroundStyle(PrayerTheme.deepText.opacity(0.6))
            Text(prayer.name)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(PrayerTheme.deepText)
            Spacer()
            Text(prayer.formattedTime(prayer.iqamaTime))
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(PrayerTheme.mutedText)
        }
    }
}

// MARK: - Home Screen: Large

struct LargePrayerWidgetView: View {
    let entry: PrayerWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let day = entry.day {
                VStack(alignment: .leading, spacing: 2) {
                    Text(day.islamicDate.display)
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .foregroundStyle(PrayerTheme.deepText)

                    if let next = day.nextPrayer(after: entry.date) {
                        Text("Next Prayer: \(next.name) · \(next.remainingTimeString(from: entry.date))")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(PrayerTheme.mutedText)
                    }
                }

                VStack(spacing: 8) {
                    ForEach(day.orderedPrayers) { prayer in
                        LargeRow(prayer: prayer, isNext: day.nextPrayer(after: entry.date)?.id == prayer.id)
                    }
                }
            } else {
                UnavailableView(message: entry.errorMessage)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(for: .widget) { PrayerTheme.backgroundGradient }
    }
}

private struct LargeRow: View {
    let prayer: PrayerEntry
    let isNext: Bool

    var body: some View {
        HStack {
            Label(prayer.name, systemImage: prayer.symbolName)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(isNext ? .white : PrayerTheme.deepText)
                .labelStyle(.titleAndIcon)

            Spacer()

            VStack(alignment: .trailing, spacing: 1) {
                Text("Start \(prayer.formattedTime(prayer.startTime ?? prayer.iqamaTime))")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                Text("Iqama \(prayer.formattedTime(prayer.iqamaTime))")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
            }
            .foregroundStyle(isNext ? .white.opacity(0.95) : PrayerTheme.mutedText)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isNext ? AnyShapeStyle(PrayerTheme.cardGradient) : AnyShapeStyle(Color.white.opacity(0.5)))
        }
    }
}

// MARK: - Lock Screen: Circular

struct CircularPrayerWidgetView: View {
    let entry: PrayerWidgetEntry

    var body: some View {
        if let next = entry.day?.nextPrayer(after: entry.date) {
            VStack(spacing: 2) {
                Image(systemName: next.symbolName)
                    .font(.system(size: 14, weight: .semibold))
                    .widgetAccentable()
                Text(next.name)
                    .font(.system(size: 11, weight: .bold))
                Text(next.remainingTimeString(from: entry.date))
                    .font(.system(size: 9, weight: .medium))
                    .minimumScaleFactor(0.7)
            }
            .containerBackground(for: .widget) { Color.clear }
        } else {
            Image(systemName: "moon.stars.fill")
                .widgetAccentable()
                .containerBackground(for: .widget) { Color.clear }
        }
    }
}

// MARK: - Lock Screen: Rectangular

struct RectangularPrayerWidgetView: View {
    let entry: PrayerWidgetEntry

    var body: some View {
        if let next = entry.day?.nextPrayer(after: entry.date) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Next Prayer: \(next.name)")
                    .font(.system(size: 14, weight: .bold))
                    .widgetAccentable()
                Text(next.remainingTimeString(from: entry.date))
                    .font(.system(size: 12, weight: .semibold))
            }
            .containerBackground(for: .widget) { Color.clear }
        } else {
            Text(entry.errorMessage ?? "No data")
                .font(.system(size: 12))
                .containerBackground(for: .widget) { Color.clear }
        }
    }
}

// MARK: - Lock Screen: Inline

struct InlinePrayerWidgetView: View {
    let entry: PrayerWidgetEntry

    var body: some View {
        if let next = entry.day?.nextPrayer(after: entry.date) {
            Text("Next Prayer: \(next.name) · \(next.remainingTimeString(from: entry.date))")
                .containerBackground(for: .widget) { Color.clear }
        } else {
            Text("Prayer times unavailable")
                .containerBackground(for: .widget) { Color.clear }
        }
    }
}

// MARK: - Shared

struct UnavailableView: View {
    let message: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: "wifi.slash")
                .font(.title3)
                .foregroundStyle(PrayerTheme.deepText.opacity(0.6))
            Text(message ?? "Prayer times unavailable")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(PrayerTheme.deepText.opacity(0.8))
        }
    }
}
