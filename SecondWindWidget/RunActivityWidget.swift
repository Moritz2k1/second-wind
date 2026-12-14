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
}

/// Distance, pace and time in zone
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
