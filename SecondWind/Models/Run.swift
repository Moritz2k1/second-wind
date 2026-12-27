//
//  Run.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 24.11.26.
//

import Foundation
import SwiftData

/// Finished run - saved on device
@Model
final class Run {
    
    // Attributes
    var startDate: Date
    var duration: TimeInterval
    
    // From GPS, approximate
    var distanceKm: Double
    
    // Zone the user picked before run
    var targetZoneId: Int
    var timeInTargetZone: TimeInterval
    
    // Strategy picked before run
    var strategy: FeedbackStrategy = FeedbackStrategy.static
    
    // GPS positions
    var route: [RoutePoint] = []
    
    init(
        startDate: Date,
        duration: TimeInterval,
        distanceKm: Double,
        targetZoneId: Int,
        timeInTargetZone: TimeInterval,
        strategy: FeedbackStrategy = .static,
        route: [RoutePoint] = []
    ) {
        self.startDate = startDate
        self.duration = duration
        self.distanceKm = distanceKm
        self.targetZoneId = targetZoneId
        self.timeInTargetZone = timeInTargetZone
        self.strategy = strategy
        self.route = route
    }
    
    /// Zone matching target zone id, nil if id is unknown
    var targetZone: TrainingZone? {
        for zone in TrainingZone.zones {
            if zone.id == targetZoneId {
                return zone
            }
        }

        return nil
    }
    
    /// Share of run spent in target zone
    var timeInZoneRatio: Double {
        guard duration > 0 else { return 0 }
        return min(timeInTargetZone / duration, 1)
    }
    
    /// Average seconds per km
    var paceSecondsPerKm: TimeInterval? {
        guard distanceKm > 0 else { return nil }
        return duration / distanceKm
    }
}
