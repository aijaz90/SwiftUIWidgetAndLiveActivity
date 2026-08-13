//
//  PrayerLiveActivity.swift
//  MyPoolWidgetExtension
//
//  Lock Screen / Dynamic Island presentation for the prayer Live Activity:
//  mosque name as title, start/iqama time boxes, and a gradient progress bar
//  that fills from start time to iqama time.
//

import ActivityKit
import SwiftUI
import WidgetKit

struct PrayerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PrayerActivityAttributes.self) { context in
            PrayerActivityLockScreenView(context: context)
                .activityBackgroundTint(Color.white.opacity(0.9))
                .activitySystemActionForegroundColor(PrayerTheme.deepText)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(context.attributes.mosqueName)
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .lineLimit(1)
                        Text(context.attributes.prayerName)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("IQAMA")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.secondary)
                        Text(context.state.iqamaTime, style: .time)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(timerInterval: context.state.startTime...context.state.iqamaTime, countsDown: false) {
                        EmptyView()
                    } currentValueLabel: {
                        EmptyView()
                    }
                    .tint(PrayerTheme.cardGradient)
                    .padding(.top, 4)
                }
            } compactLeading: {
                Image(systemName: "moon.stars.fill")
                    .foregroundStyle(.mint)
            } compactTrailing: {
                Text(timerInterval: Date()...context.state.iqamaTime, countsDown: true, showsHours: false)
                    .font(.system(size: 12, weight: .semibold, design: .rounded).monospacedDigit())
                    .frame(width: 44)
            } minimal: {
                Image(systemName: "moon.stars.fill")
                    .foregroundStyle(.mint)
            }
        }
    }
}

struct PrayerActivityLockScreenView: View {
    let context: ActivityViewContext<PrayerActivityAttributes>

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Label(context.attributes.mosqueName, systemImage: "building.columns.fill")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(PrayerTheme.deepText)
                    .lineLimit(1)
                Spacer()
                Text(context.attributes.prayerName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(PrayerTheme.mutedText)
            }

            HStack(spacing: 12) {
                ActivityTimeBox(title: "Start", date: context.state.startTime)
                ActivityTimeBox(title: "Iqama", date: context.state.iqamaTime)
            }

            ProgressView(timerInterval: context.state.startTime...context.state.iqamaTime, countsDown: false) {
                EmptyView()
            } currentValueLabel: {
                EmptyView()
            }
            .tint(PrayerTheme.cardGradient)
            .progressViewStyle(.linear)
        }
        .padding(16)
    }
}

private struct ActivityTimeBox: View {
    let title: String
    let date: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.white.opacity(0.85))
            Text(date, style: .time)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PrayerTheme.cardGradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

#Preview("Lock Screen", as: .content, using: PrayerActivityAttributes.preview) {
    PrayerLiveActivity()
} contentStates: {
    PrayerActivityAttributes.ContentState.justStarted
    PrayerActivityAttributes.ContentState.almostIqama
}

#Preview("Dynamic Island Compact", as: .dynamicIsland(.compact), using: PrayerActivityAttributes.preview) {
    PrayerLiveActivity()
} contentStates: {
    PrayerActivityAttributes.ContentState.justStarted
    PrayerActivityAttributes.ContentState.almostIqama
}

#Preview("Dynamic Island Expanded", as: .dynamicIsland(.expanded), using: PrayerActivityAttributes.preview) {
    PrayerLiveActivity()
} contentStates: {
    PrayerActivityAttributes.ContentState.justStarted
    PrayerActivityAttributes.ContentState.almostIqama
}

#Preview("Dynamic Island Minimal", as: .dynamicIsland(.minimal), using: PrayerActivityAttributes.preview) {
    PrayerLiveActivity()
} contentStates: {
    PrayerActivityAttributes.ContentState.justStarted
}
