//
//  RunActivityAttributes.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 14.12.26.
//

import ActivityKit
import Foundation

/// Data for lock screen widget
nonisolated struct RunActivityAttributes: ActivityAttributes {
    
    // Changes during run - sent with every update
    nonisolated struct ContentState: Codable, Hashable {
        var heartRate: Int
        var zoneStatus: ZoneStatus
        var distanceKm: Double
        var paceSecondsPerKm: TimeInterval?
        var timeInZoneRatio: Double
        var isPaused: Bool
        
        // Changes in dynamic runs
        var targetRange: String
        var zoneShift: Int
    }
    
    // Fixed
    let zoneId: Int
    let zoneName: String
    let zoneTitle: String
}
