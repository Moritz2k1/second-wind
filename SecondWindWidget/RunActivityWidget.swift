//
//  RunLiveActivityWidget.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 14.12.26.
//

import ActivityKit
import SwiftUI
import WidgetKit

extension RunActivityAttributes.ContentState {
    
    var heartRateText: String {
        heartRate > 0 ? "\(heartRate)" : "--"
    }
    
    // Pause wins over zone status
    var statusText: String {
        isPaused ? "Paused" : zoneStatus.text
    }
    
    var statusIcon: String {
        isPaused ? "pause.circle.fill" : zoneStatus.systemImage
    }
    
    var statusColor: Color {
        zoneStatus.isInZone && !isPaused ? ColorToken.zoneStatusInside : ColorToken.zoneStatusOutside
    }
    
    // Shift replaces "Target" once zone moved - keeps text short
    var targetText: String {
        if zoneShift > 0 {
            return "\(targetRange) (+\(zoneShift))"
        }
        
        if zoneShift < 0 {
            return "\(targetRange) (−\(abs(zoneShift)))"
        }
        
        return "Target \(targetRange)"
    }
}

/// For Preview
extension RunActivityAttributes {
    static var preview: RunActivityAttributes {
        RunActivityAttributes(zoneId: 2, zoneName: "Zone 2", zoneTitle: "Endurance")
    }
}

/// Zone Stats
struct RunStatsRow: View {
    let state: RunActivityAttributes.ContentState
    
    var body: some View {
        HStack {
            stat(value: RunFormat.distance(state.distanceKm), unit: "km")
            Spacer()
            stat(value: RunFormat.pace(state.paceSecondsPerKm), unit: "/km")
            Spacer()
            stat(value: RunFormat.percent(state.timeInZoneRatio), unit: "in zone")
        }
    }
    
    private func stat(value: String, unit: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.small / 2) {
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundStyle(ColorToken.metricValue)
            
            Text(unit)
                .font(.caption)
                .foregroundStyle(ColorToken.metricUnit)
        }
    }
}

/// Widget
struct RunLockScreenView: View {
    let attributes: RunActivityAttributes
    let state: RunActivityAttributes.ContentState
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            header
            heartRateRow
            RunStatsRow(state: state)
        }
        .padding(Spacing.medium)
        .background(ColorToken.liveActivityBackground)
    }
    
    // Zone and bpm range
    private var header: some View {
        HStack {
            Text("\(attributes.zoneName) · \(attributes.zoneTitle)")
                .font(.subheadline.bold())
                .foregroundStyle(ColorToken.zoneColor(zoneId: attributes.zoneId))
            
            Spacer()
            
            Text(state.targetText)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(ColorToken.secondaryText)
        }
    }
    
    private var heartRateRow: some View {
        HStack(alignment: .firstTextBaseline) {
            Image(systemName: "heart.fill")
                .foregroundStyle(ColorToken.heartIcon)
            
            Text(state.heartRateText)
                .font(.largeTitle.bold().monospacedDigit())
                .foregroundStyle(ColorToken.metricValue)
            
            Text("bpm")
                .font(.subheadline)
                .foregroundStyle(ColorToken.metricUnit)
            
            Spacer()
            
            Label(state.statusText, systemImage: state.statusIcon)
                .font(.subheadline.bold())
                .foregroundStyle(state.statusColor)
        }
    }
}

/// Live Activity during run
struct RunActivityWidget: Widget {
    
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RunActivityAttributes.self) { context in
            RunLockScreenView(attributes: context.attributes, state: context.state)
                .activityBackgroundTint(ColorToken.liveActivityBackground)
                .activitySystemActionForegroundColor(ColorToken.primaryText)
            
        } dynamicIsland: { context in
            DynamicIsland {
                // Long press on island
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.state.heartRateText, systemImage: "heart.fill")
                        .font(.title2.bold().monospacedDigit())
                        .foregroundStyle(ColorToken.metricValue)
                }
                
                DynamicIslandExpandedRegion(.trailing) {
                    Label(context.state.statusText, systemImage: context.state.statusIcon)
                        .font(.caption.bold())
                        .foregroundStyle(context.state.statusColor)
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    RunStatsRow(state: context.state)
                }
            } compactLeading: {
                // Left of camera
                Text(context.state.heartRateText)
                    .monospacedDigit()
                    .foregroundStyle(ColorToken.heartIcon)
            } compactTrailing: {
                // Right of camera
                Image(systemName: context.state.statusIcon)
                    .foregroundStyle(context.state.statusColor)
            } minimal: {
                // When another app also shows an activity
                Image(systemName: context.state.statusIcon)
                    .foregroundStyle(context.state.statusColor)
            }
            .keylineTint(ColorToken.zoneColor(zoneId: context.attributes.zoneId))
        }
    }
}

#Preview("Lock screen", as: .content, using: RunActivityAttributes.preview) {
    RunActivityWidget()
} contentStates: {
    RunActivityAttributes.ContentState(
        heartRate: 128,
        zoneStatus: .below(by: 11),
        distanceKm: 2.4,
        paceSecondsPerKm: 372,
        timeInZoneRatio: 0.64,
        isPaused: false,
        targetRange: "139–156 bpm",
        zoneShift: 0
    )
    
    RunActivityAttributes.ContentState(
        heartRate: 147,
        zoneStatus: .inZone,
        distanceKm: 3.1,
        paceSecondsPerKm: 345,
        timeInZoneRatio: 0.71,
        isPaused: false,
        targetRange: "133–150 bpm",
        zoneShift: -6
    )
}
