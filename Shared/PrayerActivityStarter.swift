//
//  PrayerActivityStarter.swift
//  MyPool
//
//  Starts/ends the prayer Live Activity. Called from the Notification Service
//  Extension when a push arrives, and from the app for local preview/testing.
//

import ActivityKit
import Foundation

enum PrayerActivityStarter {
    static func start(mosqueName: String, prayerName: String, startTime: Date, iqamaTime: Date) async {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            debugLog("blocked: Live Activities not enabled (areActivitiesEnabled=false)")
            return
        }

        await endAll()

        let attributes = PrayerActivityAttributes(mosqueName: mosqueName, prayerName: prayerName)
        let state = PrayerActivityAttributes.ContentState(startTime: startTime, iqamaTime: iqamaTime)
        let content = ActivityContent(state: state, staleDate: iqamaTime)

        do {
            let activity = try Activity.request(attributes: attributes, content: content, pushType: .token)
            debugLog("started id=\(activity.id) state=\(activity.activityState)")
        } catch {
            debugLog("failed: \(error)")
        }
    }

    private static func debugLog(_ message: String) {
        print("PrayerActivityStarter: \(message)")
        AppGroup.userDefaults.set("\(Date()): \(message)", forKey: "debug_activity_status")
    }

    static func endAll() async {
        for activity in Activity<PrayerActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }
}
