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
