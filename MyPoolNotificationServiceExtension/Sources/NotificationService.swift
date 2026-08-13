//
//  NotificationService.swift
//  MyPoolNotificationServiceExtension
//
//  Runs whenever a push with `mutable-content: 1` arrives — independent of
//  whether the host app is running or was force-quit — so it's the most
//  reliable place to refresh the App-Group cache, reload the widget, and
//  download/attach a notification image if the payload includes one.
//

import UserNotifications
import WidgetKit

final class NotificationService: UNNotificationServiceExtension {
    private var contentHandler: ((UNNotificationContent) -> Void)?
    private var bestAttemptContent: UNMutableNotificationContent?

    override func didReceive(_ request: UNNotificationRequest, withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void) {
        self.contentHandler = contentHandler
        let mutableContent = (request.content.mutableCopy() as? UNMutableNotificationContent) ?? UNMutableNotificationContent()
        bestAttemptContent = mutableContent

        Task {
            async let refreshResult: PrayerTimesDay? = try? await PrayerTimesService.fetchToday()
            async let attachment: UNNotificationAttachment? = Self.downloadImageAttachment(from: request.content.userInfo)
            async let activityHandled: Void = Self.handleActivityAction(from: request.content.userInfo)

            if let day = await refreshResult {
                PrayerTimesCache.save(day)
                WidgetCenter.shared.reloadAllTimelines()

                // Only fall back to a generated summary if the push didn't already carry its
                // own custom title/body (e.g. a silent, alert-less push).
                if let next = day.nextPrayer() {
                    if mutableContent.title.isEmpty {
                        mutableContent.title = "Prayer Times Updated"
                    }
                    if mutableContent.body.isEmpty {
                        mutableContent.body = "\(next.name) — Start \(next.formattedTime(next.startTime ?? next.iqamaTime)) · Iqama \(next.formattedTime(next.iqamaTime))"
                    }
                }
            }

            if let attachment = await attachment {
                mutableContent.attachments = [attachment]
            }

            await activityHandled
            deliver()
        }
    }

    override func serviceExtensionTimeWillExpire() {
        deliver()
    }

    private func deliver() {
        guard let bestAttemptContent, let contentHandler else { return }
        self.bestAttemptContent = nil
        self.contentHandler = nil
        contentHandler(bestAttemptContent)
    }

    /// Looks for an image URL under our own `imageUrl` data key, falling back to Firebase's
    /// `fcm_options.image` convention, downloads it, and wraps it as a notification attachment.
    private static func downloadImageAttachment(from userInfo: [AnyHashable: Any]) async -> UNNotificationAttachment? {
        guard let urlString = imageURLString(from: userInfo), let url = URL(string: urlString) else { return nil }

        do {
            let (tempURL, _) = try await URLSession.shared.download(from: url)
            let fileExtension = url.pathExtension.isEmpty ? "jpg" : url.pathExtension
            let destination = tempURL.deletingLastPathComponent()
                .appendingPathComponent(UUID().uuidString)
                .appendingPathExtension(fileExtension)
            try FileManager.default.moveItem(at: tempURL, to: destination)
            return try UNNotificationAttachment(identifier: "image", url: destination, options: nil)
        } catch {
            // Best effort: a failed/slow image download should never block the rest of the
            // notification (prayer refresh, title/body) from being delivered.
            return nil
        }
    }

    private static func imageURLString(from userInfo: [AnyHashable: Any]) -> String? {
        if let direct = userInfo["imageUrl"] as? String {
            return direct
        }
        if let fcmOptions = userInfo["fcm_options"] as? [String: Any], let image = fcmOptions["image"] as? String {
            return image
        }
        return nil
    }

    /// Starts, refreshes, or ends the "prayer time started" Live Activity based on the push's
    /// `activityAction` data field ("start" or "end"). FCM data payloads are always
    /// string-valued, so times arrive as ISO 8601 strings.
    private static func handleActivityAction(from userInfo: [AnyHashable: Any]) async {
        guard let action = userInfo["activityAction"] as? String else { return }

        if action == "end" {
            await PrayerActivityStarter.endAll()
            return
        }

        guard action == "start",
              let mosqueName = userInfo["mosqueName"] as? String,
              let prayerName = userInfo["prayerName"] as? String,
              let startTimeString = userInfo["activityStartTime"] as? String,
              let iqamaTimeString = userInfo["activityIqamaTime"] as? String,
              let startTime = ISO8601DateFormatter().date(from: startTimeString),
              let iqamaTime = ISO8601DateFormatter().date(from: iqamaTimeString) else { return }

        await PrayerActivityStarter.start(mosqueName: mosqueName, prayerName: prayerName, startTime: startTime, iqamaTime: iqamaTime)
    }
}
