//
//  PushTokenStore.swift
//  MyPool
//
//  Publishes the current FCM registration token so the UI can display it —
//  handy for pointing a test push at this exact install.
//

import Combine
import Foundation

@MainActor
final class PushTokenStore: ObservableObject {
    static let shared = PushTokenStore()

    @Published var fcmToken: String?

    private init() {}
}
