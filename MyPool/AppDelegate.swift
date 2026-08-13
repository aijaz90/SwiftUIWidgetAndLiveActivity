//
//  AppDelegate.swift
//  MyPool
//
//  Configures Firebase Cloud Messaging and APNs, and refreshes the prayer
//  times widget whenever a push notification arrives — whether the app is
//  in the foreground, background, or was woken up just to handle the push.
//

import FirebaseCore
import FirebaseMessaging
import UIKit
import UserNotifications
import WidgetKit

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()
        Messaging.messaging().delegate = self
        UNUserNotificationCenter.current().delegate = self

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error {
                print("Notification authorization error: \(error)")
            }
            guard granted else { return }
            Task { @MainActor in
                application.registerForRemoteNotifications()
            }
        }

        return true
    }

    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        Messaging.messaging().apnsToken = deviceToken
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("Failed to register for remote notifications: \(error)")
    }

    /// Handles a push while the app is running (foreground or background).
    /// Killed-app / no-network delivery is instead covered by
    /// `MyPoolNotificationServiceExtension`, which runs independently of the
    /// host app for any push that sets `mutable-content`.
    func application(
        _ application: UIApplication,
        didReceiveRemoteNotification userInfo: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        Task {
            let result = await PrayerPushRefresher.refresh()
            completionHandler(result)
        }
    }
}

extension AppDelegate: MessagingDelegate {
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        PushTokenStore.shared.fcmToken = fcmToken
        if let fcmToken {
            print("FCM registration token: \(fcmToken)")
            // Persisted for local testing convenience only (e.g. reading it back via the
            // App Group container from a shell script) — not used by any runtime logic.
            AppGroup.userDefaults.set(fcmToken, forKey: "debug_fcm_token")
        }
    }
}

extension AppDelegate: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        _ = await PrayerPushRefresher.refresh()
    }
}
