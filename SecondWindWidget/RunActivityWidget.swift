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
