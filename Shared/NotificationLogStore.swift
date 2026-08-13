//
//  NotificationLogStore.swift
//  MyPool
//
//  Persists a small history of received pushes (title/body/image) in the
//  App Group so both the host app and the widget extension can show what
//  was last delivered — the notification's own attachment lives in a
//  system-managed tmp folder that isn't guaranteed to stick around, so we
//  keep our own copy of the image alongside the log entry.
//

import Foundation

struct NotificationLogEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let date: Date
    let title: String
    let body: String
    let imageFileName: String?
}

enum NotificationLogStore {
    private static let logKey = "notification_log_entries"
    private static let maxEntries = 20

    private static var imagesDirectory: URL? {
        guard let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: AppGroup.identifier) else {
            return nil
        }
        let directory = container.appendingPathComponent("NotificationImages", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    /// Copies a downloaded image (still sitting at a system tmp URL) into the App Group
    /// container so it survives independently of the notification's own attachment lifecycle.
    static func saveImage(fromTemporaryURL sourceURL: URL, fileExtension: String) -> String? {
        guard let directory = imagesDirectory else { return nil }
        let fileName = "\(UUID().uuidString).\(fileExtension)"
        let destination = directory.appendingPathComponent(fileName)
        do {
            try FileManager.default.copyItem(at: sourceURL, to: destination)
            return fileName
        } catch {
            return nil
        }
    }

    static func imageURL(for fileName: String) -> URL? {
        imagesDirectory?.appendingPathComponent(fileName)
    }

    @discardableResult
    static func append(title: String, body: String, imageFileName: String?) -> NotificationLogEntry {
        let entry = NotificationLogEntry(id: UUID(), date: Date(), title: title, body: body, imageFileName: imageFileName)
        var entries = loadAll()
        entries.insert(entry, at: 0)

        let trimmed = Array(entries.prefix(maxEntries))
        let dropped = entries.dropFirst(maxEntries)
        for old in dropped {
            if let fileName = old.imageFileName, let url = imageURL(for: fileName) {
                try? FileManager.default.removeItem(at: url)
            }
        }

        save(trimmed)
        return entry
    }

    static func loadAll() -> [NotificationLogEntry] {
        guard let data = AppGroup.userDefaults.data(forKey: logKey),
              let entries = try? JSONDecoder().decode([NotificationLogEntry].self, from: data) else {
            return []
        }
        return entries
    }

    static func latest() -> NotificationLogEntry? {
        loadAll().first
    }

    private static func save(_ entries: [NotificationLogEntry]) {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        AppGroup.userDefaults.set(data, forKey: logKey)
    }
}
