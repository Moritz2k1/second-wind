//
//  HRVCalculator.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 27.12.26.
//

import Foundation

/// Calculates HRV metrics from RR intervals
struct HRVCalculator {
    
    /// Newest intervals within given duration
    static func window(_ intervals: [Double], duration: TimeInterval) -> [Double] {
        var window: [Double] = []
        var total: Double = 0
        
        // Intervals are in ms
        let limit: Double = duration * 1000
        
        // Newest first
        for interval in intervals.reversed() {
            if total + interval > limit {
                break
            }
            
            window.append(interval)
            total += interval
        }
        
        // Restore original order
        return window.reversed()
    }
}
