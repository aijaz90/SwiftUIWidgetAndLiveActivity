//
//  PrayerPushRefresher.swift
//  MyPool
//
//  Shared "a push arrived, go refresh" routine used from both the
//  foreground/background app delegate callbacks.
//

import UIKit
import WidgetKit

@MainActor
enum PrayerPushRefresher {
    @discardableResult
    static func refresh() async -> UIBackgroundFetchResult {
        do {
            let day = try await PrayerTimesService.fetchToday()
            PrayerTimesCache.save(day)
            WidgetCenter.shared.reloadAllTimelines()
            return .newData
        } catch {
            print("Push-triggered prayer time refresh failed: \(error)")
            return .failed
        }
    }
}
