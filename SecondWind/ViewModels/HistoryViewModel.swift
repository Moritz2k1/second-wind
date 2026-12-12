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
    
    /// Totals for stat tiles
    func statistics(for runs: [Run]) -> RunStatistics {
        RunStatistics(runs: runs)
    }
    
    /// Bars for weekly chart
    func weeklyDistance(for runs: [Run]) -> [WeeklyDistance] {
        RunStatistics.weeklyDistance(of: runs)
    }
}
