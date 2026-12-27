//
//  ZoneAdjuster.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 27.12.26.
//

import Foundation

/// Shifts zones so aerobic threshold matches DFA-α1
struct ZoneAdjuster {
    
    /// Shift in bpm after one new α1 value
    static func nextShift(current shift: Int, alpha1: Double, heartRate: Int, maxHeartRate: Int) -> Int {
        let assumed: Double = Double(maxHeartRate) * Configuration.aerobicThresholdPercent
        let threshold: Int = Int(assumed.rounded()) + shift
        
        let lowerLimit: Double = Configuration.alpha1Threshold - Configuration.alpha1Margin
        let upperLimit: Double = Configuration.alpha1Threshold + Configuration.alpha1Margin
        
        var newShift: Int = shift
        
        // Threshold is lower
        if alpha1 < lowerLimit && heartRate < threshold {
            newShift -= Configuration.zoneShiftStep
        }
        
        // Threshold is higher
        if alpha1 > upperLimit && heartRate > threshold {
            newShift += Configuration.zoneShiftStep
        }
        
        // Keep within max shift
        newShift = max(newShift, -Configuration.maxZoneShift)
        newShift = min(newShift, Configuration.maxZoneShift)
        
        return newShift
    }
}
