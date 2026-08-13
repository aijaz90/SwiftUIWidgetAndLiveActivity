//
//  ContentView.swift
//  MyPool
//
//  Created by Aijaz on 10/08/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = PrayersTimeViewModel()
    @ObservedObject private var pushTokenStore = PushTokenStore.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header

                    if let day = viewModel.day {
                        NextPrayerCard(day: day)

                        VStack(spacing: 10) {
                            ForEach(day.orderedPrayers) { prayer in
                                PrayerRow(prayer: prayer, isNext: viewModel.nextPrayer?.id == prayer.id)
                            }
                        }
                    } else if viewModel.isLoading {
                        ProgressView("Loading prayer times…")
                            .padding(.top, 60)
                            .frame(maxWidth: .infinity)
                    } else {
                        ContentUnavailableView(
                            "No Prayer Times",
                            systemImage: "wifi.slash",
                            description: Text(viewModel.errorMessage ?? "Pull to refresh to try again.")
                        )
                        .padding(.top, 40)
                    }

                    if let errorMessage = viewModel.errorMessage, viewModel.day != nil {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    PushTokenCard(token: pushTokenStore.fcmToken)

                    if let day = viewModel.day {
                        LiveActivityDebugCard(day: day)
                    }
                }
                .padding(20)
            }
            .refreshable { await viewModel.refresh() }
            .background(PrayerTheme.backgroundGradient.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
        }
        .task { await viewModel.loadIfNeeded() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("MyPool Prayer Times")
                .font(.system(size: 13, weight: .bold))
                .tracking(1.2)
                .foregroundStyle(PrayerTheme.deepText.opacity(0.7))
            Text(viewModel.day?.islamicDate.display ?? "Today")
                .font(.system(.title, design: .rounded, weight: .bold))
                .foregroundStyle(PrayerTheme.deepText)
        }
    }
}

private struct NextPrayerCard: View {
    let day: PrayerTimesDay

    var body: some View {
        if let next = day.nextPrayer() {
            VStack(alignment: .leading, spacing: 10) {
                Label("Next Prayer: \(next.name)", systemImage: "bell.fill")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.9))

                Text(next.remainingTimeString())
                    .font(.system(.largeTitle, design: .rounded, weight: .heavy))
                    .foregroundStyle(.white)

                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("START").font(.system(size: 10, weight: .semibold)).foregroundStyle(.white.opacity(0.75))
                        Text(next.formattedTime(next.startTime ?? next.iqamaTime))
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("IQAMA").font(.system(size: 10, weight: .semibold)).foregroundStyle(.white.opacity(0.75))
                        Text(next.formattedTime(next.iqamaTime))
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PrayerTheme.cardGradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: .mint.opacity(0.35), radius: 16, y: 8)
        }
    }
}

private struct PrayerRow: View {
    let prayer: PrayerEntry
    let isNext: Bool

    var body: some View {
        HStack {
            Image(systemName: prayer.symbolName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(isNext ? .white : PrayerTheme.deepText)
                .frame(width: 28)

            Text(prayer.name)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(isNext ? .white : PrayerTheme.deepText)

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("Start \(prayer.formattedTime(prayer.startTime ?? prayer.iqamaTime))")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                Text("Iqama \(prayer.formattedTime(prayer.iqamaTime))")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
            }
            .foregroundStyle(isNext ? .white.opacity(0.95) : PrayerTheme.mutedText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isNext ? AnyShapeStyle(PrayerTheme.cardGradient) : AnyShapeStyle(Color.white.opacity(0.55)))
        }
    }
}

private struct PushTokenCard: View {
    let token: String?
    @State private var didCopy = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("PUSH TOKEN (DEBUG)")
                .font(.system(size: 10, weight: .bold))
                .tracking(1.0)
                .foregroundStyle(PrayerTheme.mutedText)

            if let token {
                Text(token)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(PrayerTheme.deepText)
                    .lineLimit(2)
                    .truncationMode(.middle)

                Button {
                    UIPasteboard.general.string = token
                    didCopy = true
                    Task {
                        try? await Task.sleep(for: .seconds(1.5))
                        didCopy = false
                    }
                } label: {
                    Label(didCopy ? "Copied" : "Copy Token", systemImage: didCopy ? "checkmark" : "doc.on.doc")
                        .font(.system(size: 12, weight: .semibold))
                }
                .buttonStyle(.bordered)
                .tint(.mint)
            } else {
                Text("Waiting for notification permission…")
                    .font(.system(size: 12))
                    .foregroundStyle(PrayerTheme.mutedText)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.55), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct LiveActivityDebugCard: View {
    let day: PrayerTimesDay
    @State private var isStarting = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("LIVE ACTIVITY (DEBUG)")
                .font(.system(size: 10, weight: .bold))
                .tracking(1.0)
                .foregroundStyle(PrayerTheme.mutedText)

            Text("Starts a demo activity (now → +20 min) to preview the Lock Screen / Dynamic Island UI without a real push.")
                .font(.system(size: 12))
                .foregroundStyle(PrayerTheme.mutedText)

            HStack(spacing: 10) {
                Button {
                    isStarting = true
                    Task {
                        let name = day.nextPrayer()?.name ?? "Fajr"
                        await PrayerActivityStarter.start(
                            mosqueName: "MyPool Community Mosque",
                            prayerName: name,
                            startTime: Date(),
                            iqamaTime: Date().addingTimeInterval(20 * 60)
                        )
                        isStarting = false
                    }
                } label: {
                    Label("Preview", systemImage: "sparkles")
                        .font(.system(size: 12, weight: .semibold))
                }
                .buttonStyle(.borderedProminent)
                .tint(.mint)
                .disabled(isStarting)

                Button(role: .destructive) {
                    Task { await PrayerActivityStarter.endAll() }
                } label: {
                    Label("End", systemImage: "stop.fill")
                        .font(.system(size: 12, weight: .semibold))
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.55), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

#Preview {
    ContentView()
}
