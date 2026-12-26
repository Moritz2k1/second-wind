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
        
        // Window not full yet
        guard intervals.reduce(0, +) >= Configuration.rmssdWindow * 1000 else { return nil }
        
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
    
    /// Deviation from trend lines for one box size
    private static func fluctuation(_ profile: [Double], boxSize: Int) -> Double {
        let boxCount: Int = profile.count / boxSize
        var sumOfSquares: Double = 0
        
        // Position inside a box - 0, 1, 2, ...
        var positions: [Double] = []
        
        for pos in 0..<boxSize {
            positions.append(Double(pos))
        }
        
        for box in 0..<boxCount {
            let start: Int = box * boxSize
            let values: [Double] = Array(profile[start..<start + boxSize])
            let line = linearFit(x: positions, y: values)
            
            // Distance of each point to trend line
            for index in 0..<boxSize {
                let trend: Double = line.slope * positions[index] + line.intercept
                let residual: Double = values[index] - trend
                sumOfSquares += residual * residual
            }
        }
        
        let usedPoints: Double = Double(boxCount * boxSize)
        return (sumOfSquares / usedPoints).squareRoot()
    }
    
    /// Short-term scaling exponent of RR intervals
    static func dfaAlpha1(_ intervals: [Double]) -> Double? {
        guard intervals.count >= Configuration.dfaMinIntervals else { return nil }
        
        // Running total of deviations from mean
        let mean: Double = intervals.reduce(0, +) / Double(intervals.count)
        var profile: [Double] = []
        var total: Double = 0
        
        for interval in intervals {
            total += interval - mean
            profile.append(total)
        }
        
        var logSizes: [Double] = []
        var logFluctuations: [Double] = []
        
        for boxSize in Configuration.dfaBoxSizes {
            let value: Double = fluctuation(profile, boxSize: boxSize)
            
            // log of 0 is undefined
            guard value > 0 else { return nil }
            
            logSizes.append(log10(Double(boxSize)))
            logFluctuations.append(log10(value))
        }
        
        // Slope in log-log plot
        return linearFit(x: logSizes, y: logFluctuations).slope
    }
    
    /// DFA-α1 of newest window, nil if too many artifacts
    static func currentAlpha1(_ intervals: [Double]) -> Double? {
        
        // Window not full yet
        guard intervals.reduce(0, +) >= Configuration.dfaWindow * 1000 else { return nil }
        
        let recent: [Double] = window(intervals, duration: Configuration.dfaWindow)
        let filtered: RRFilterResult = RRFilter.filter(recent)
        
        guard filtered.artifactRate <= Configuration.dfaMaxArtifactRate else { return nil }
        
        return dfaAlpha1(filtered.clean)
    }
}
