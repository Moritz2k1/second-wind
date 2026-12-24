//
//  RRFilter.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 24.12.26.
//

import Foundation

/// Result of artifact filtering
struct RRFilterResult {
    
    // Intervals without artifacts
    let clean: [Double]
    
    // Number of removed intervals
    let removed: Int
    
    // Share of removed intervals
    var artifactRate: Double {
        let total: Int = clean.count + removed
        guard total > 0 else { return 0 }
        return Double(removed) / Double(total)
    }
}

/// Removes missed and extra beats from RR intervals
struct RRFilter {
    
    /// Middle value of sorted list
    private static func median(_ values: [Double]) -> Double {
        let sorted: [Double] = values.sorted()
        let middle: Int = sorted.count / 2
        
        // Even count - average of both middle values
        if sorted.count % 2 == 0 {
            return (sorted[middle - 1] + sorted[middle]) / 2
        }
        return sorted[middle]
    }
    
    /// Returns intervals without artifacts
    static func filter(_ intervals: [Double]) -> RRFilterResult {
        var clean: [Double] = []
        var removed: Int = 0
        
        for (index, interval) in intervals.enumerated() {
            
            // Impossible for a human heart
            guard Configuration.rrValidRange.contains(interval) else {
                removed += 1
                continue
            }
            
            // Neighbours on both sides, without interval itself
            let start: Int = max(0, index - Configuration.rrNeighbourCount)
            let end: Int = min(intervals.count - 1, index + Configuration.rrNeighbourCount)
            let neighbours: [Double] = (start...end).filter { $0 != index }.map { intervals[$0] }
            
            // Too few neighbours to check - kept
            guard neighbours.count >= Configuration.rrMinNeighbours else {
                clean.append(interval)
                continue
            }
            
            // Relative distance to median of neighbours
            let reference: Double = median(neighbours)
            let deviation: Double = abs(interval - reference) / reference
            
            if deviation > Configuration.rrMaxDeviation {
                removed += 1
            } else {
                clean.append(interval)
            }
        }
        
        return RRFilterResult(clean: clean, removed: removed)
    }
}
