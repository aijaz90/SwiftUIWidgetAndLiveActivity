//
//  PrayerTheme.swift
//  MyPool
//
//  Shared mint / white gradient styling used by the app and every widget family.
//

import SwiftUI

enum PrayerTheme {
    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [Color.mint.opacity(0.9), Color.mint.opacity(0.55), Color.white],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var cardGradient: LinearGradient {
        LinearGradient(
            colors: [Color.mint, Color.teal.opacity(0.85)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static let deepText = Color(red: 0.02, green: 0.22, blue: 0.20)
    static let mutedText = Color(red: 0.02, green: 0.22, blue: 0.20).opacity(0.6)
}
