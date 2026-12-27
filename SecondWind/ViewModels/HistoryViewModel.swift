//
//  HistoryViewModel.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 25.11.26.
//

import Foundation
import Observation

@Observable
class HistoryViewModel {
    
    // Selected filters, nil = all
    var strategyFilter: FeedbackStrategy? = nil
    var zoneFilter: Int? = nil
    
    // Selected order
    var sortOrder: RunSortOrder = .newest
    
    /// True if any filter is set
    var isFiltered: Bool {
        strategyFilter != nil || zoneFilter != nil
    }
    
    /// Totals for stat tiles
    func statistics(for runs: [Run]) -> RunStatistics {
        RunStatistics(runs: runs)
    }
    
    /// Bars for weekly chart
    func weeklyDistance(for runs: [Run]) -> [WeeklyDistance] {
        RunStatistics.weeklyDistance(of: runs)
    }
    
    /// Runs matching filters in selected order
    func visibleRuns(from runs: [Run]) -> [Run] {
        var result: [Run] = []
        
        for run in runs {
            // Skip runs not matching filter
            if let strategyFilter, run.strategy != strategyFilter {
                continue
            }
            
            if let zoneFilter, run.targetZoneId != zoneFilter {
                continue
            }
            
            result.append(run)
        }
        
        return sorted(result)
    }
    
    /// Runs in selected order
    private func sorted(_ runs: [Run]) -> [Run] {
        return runs.sorted(by: comesFirst)
    }

    /// True if first run should be shown above second run
    private func comesFirst(_ first: Run, _ second: Run) -> Bool {
        switch sortOrder {
        case .newest:
            return first.startDate > second.startDate
            
        case .oldest:
            return first.startDate < second.startDate
            
        case .longest:
            return first.duration > second.duration
            
        case .shortest:
            return first.duration < second.duration
            
        case .farthest:
            return first.distanceKm > second.distanceKm
            
        case .fastest:
            // Runs without pace go last
            let firstPace: TimeInterval = first.paceSecondsPerKm ?? .infinity
            let secondPace: TimeInterval = second.paceSecondsPerKm ?? .infinity
            return firstPace < secondPace
            
        case .slowest:
            // Runs without pace go last
            let firstPace: TimeInterval = first.paceSecondsPerKm ?? 0
            let secondPace: TimeInterval = second.paceSecondsPerKm ?? 0
            return firstPace > secondPace
            
        case .mostInZone:
            return first.timeInZoneRatio > second.timeInZoneRatio
        }
    }
}
