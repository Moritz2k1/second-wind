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
    
    /// Root mean square of successive differences in ms
    static func rmssd(_ intervals: [Double]) -> Double? {
        
        // At least one difference needed
        guard intervals.count >= 2 else { return nil }
        
        var sumOfSquares: Double = 0
        
        for index in 1..<intervals.count {
            let difference: Double = intervals[index] - intervals[index - 1]
            sumOfSquares += difference * difference
        }
        
        let mean: Double = sumOfSquares / Double(intervals.count - 1)
        return mean.squareRoot()
    }
    
    /// RMSSD of newest window without artifacts
    static func currentRMSSD(_ intervals: [Double]) -> Double? {
        let recent: [Double] = window(intervals, duration: Configuration.rmssdWindow)
        let filtered: RRFilterResult = RRFilter.filter(recent)
        
        return rmssd(filtered.clean)
    }
    
    /// Best-fitting straight line through points
    private static func linearFit(x: [Double], y: [Double]) -> (slope: Double, intercept: Double) {
        let count: Double = Double(x.count)
        let meanX: Double = x.reduce(0, +) / count
        let meanY: Double = y.reduce(0, +) / count
        
        var numerator: Double = 0
        var denominator: Double = 0
        
        for index in 0..<x.count {
            let distanceX: Double = x[index] - meanX
            numerator += distanceX * (y[index] - meanY)
            denominator += distanceX * distanceX
        }
        
        let slope: Double = numerator / denominator
        let intercept: Double = meanY - slope * meanX
        
        return (slope, intercept)
    }
}
