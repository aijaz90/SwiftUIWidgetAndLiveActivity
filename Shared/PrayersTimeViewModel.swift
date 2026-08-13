//
//  PrayersTimeViewModel.swift
//  MyPool
//
//  Drives the app UI and is also used by the widget's timeline provider so
//  both surfaces fetch, cache and interpret prayer times identically.
//

import Combine
import Foundation
import WidgetKit

@MainActor
final class PrayersTimeViewModel: ObservableObject {
    @Published private(set) var day: PrayerTimesDay?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var lastUpdated: Date?

    init() {
        if let cached = PrayerTimesCache.load() {
            day = cached.day
            lastUpdated = cached.fetchedAt
        }
    }

    func loadIfNeeded() async {
        guard day == nil else { return }
        await refresh()
    }

    func refresh() async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await PrayerTimesService.fetchToday()
            day = result
            lastUpdated = Date()
            PrayerTimesCache.save(result)
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            if day == nil, let cached = PrayerTimesCache.load() {
                day = cached.day
                lastUpdated = cached.fetchedAt
            }
            errorMessage = "Couldn't refresh prayer times. Showing the latest saved data."
        }
        isLoading = false
    }

    var prayers: [PrayerEntry] { day?.orderedPrayers ?? [] }

    var nextPrayer: PrayerEntry? { day?.nextPrayer() }

    var currentPrayer: PrayerEntry? { day?.currentPrayer() }
}
