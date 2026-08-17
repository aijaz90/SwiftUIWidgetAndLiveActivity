//
//  PrayerTimelineProvider.swift
//  MyPoolWidgetExtension
//
//  Fetches today's prayer times (falling back to the last App-Group cached
//  snapshot) and schedules a timeline that advances the "next prayer"
//  highlight at every remaining start/iqama boundary for the day.
//

import WidgetKit

struct PrayerTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PrayerWidgetEntry {
        PrayerWidgetEntry(date: Date(), day: .preview, errorMessage: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (PrayerWidgetEntry) -> Void) {
        if context.isPreview {
            completion(PrayerWidgetEntry(date: Date(), day: .preview, errorMessage: nil))
            return
        }
        Task {
            completion(await makeEntry())
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerWidgetEntry>) -> Void) {
        Task {
            let entry = await makeEntry()
            completion(buildTimeline(from: entry))
        }
    }

    private func makeEntry() async -> PrayerWidgetEntry {
        let notification = NotificationLogStore.latest()
        do {
            let fresh = try await PrayerTimesService.fetchToday()
            PrayerTimesCache.save(fresh)
            return PrayerWidgetEntry(date: Date(), day: fresh, errorMessage: nil, notification: notification)
        } catch {
            if let cached = PrayerTimesCache.load() {
                return PrayerWidgetEntry(date: Date(), day: cached.day, errorMessage: nil, notification: notification)
            }
            return PrayerWidgetEntry(date: Date(), day: nil, errorMessage: "Unable to load prayer times", notification: notification)
        }
    }

    private func buildTimeline(from entry: PrayerWidgetEntry) -> Timeline<PrayerWidgetEntry> {
        let calendar = Calendar.current
        let now = Date()

        guard let day = entry.day else {
            let retryDate = calendar.date(byAdding: .minute, value: 15, to: now) ?? now.addingTimeInterval(900)
            return Timeline(entries: [entry], policy: .after(retryDate))
        }

        var boundaryMinutes = Set<Int>()
        for prayer in day.orderedPrayers {
            if let start = prayer.startTime { boundaryMinutes.insert(PrayerEntry.minutes(from: start)) }
            boundaryMinutes.insert(PrayerEntry.minutes(from: prayer.iqamaTime))
        }

        let seedEntry = PrayerWidgetEntry(
            date: entry.date,
            day: entry.day,
            errorMessage: entry.errorMessage,
            notification: entry.notification,
            relevance: relevance(for: day, at: entry.date, calendar: calendar)
        )

        var entries = [seedEntry]
        for minutes in boundaryMinutes.sorted() {
            guard let boundaryDate = calendar.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: now),
                  boundaryDate > now else { continue }
            // A boundary entry *is* a prayer time, so it's maximally relevant for Smart Stack.
            entries.append(PrayerWidgetEntry(date: boundaryDate, day: day, errorMessage: nil, notification: entry.notification, relevance: TimelineEntryRelevance(score: 100)))
        }
        entries.sort { $0.date < $1.date }

        let nextRefresh = calendar.nextDate(after: now, matching: DateComponents(hour: 0, minute: 5), matchingPolicy: .nextTime)
            ?? now.addingTimeInterval(3600)

        return Timeline(entries: entries, policy: .after(nextRefresh))
    }

    /// Ramps up as the next prayer approaches (score 100 right at prayer time, decaying to a
    /// baseline of 30 an hour or more out) so Smart Stack surfaces this widget when it matters.
    private func relevance(for day: PrayerTimesDay, at now: Date, calendar: Calendar) -> TimelineEntryRelevance? {
        guard let next = day.nextPrayer(after: now, calendar: calendar) else { return nil }
        let nowMinutes = calendar.component(.hour, from: now) * 60 + calendar.component(.minute, from: now)
        var targetMinutes = next.sortMinutes
        if targetMinutes < nowMinutes { targetMinutes += 24 * 60 }
        let minutesUntil = targetMinutes - nowMinutes
        return TimelineEntryRelevance(score: Float(max(30, 100 - minutesUntil)))
    }
}
