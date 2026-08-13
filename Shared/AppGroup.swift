//
//  AppGroup.swift
//  MyPool
//
//  Shared container identifier used by both the app and the widget extension
//  so the widget can read the latest fetched prayer times without a network
//  round-trip on every timeline reload.
//

import Foundation

enum AppGroup {
    static let identifier = "group.com.ai.liveactnNavstrpracticetonTpool.MyPool"

    static var userDefaults: UserDefaults {
        UserDefaults(suiteName: identifier) ?? .standard
    }
}
