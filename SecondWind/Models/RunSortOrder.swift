//
//  RunSortOrder.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 27.12.26.
//

import Foundation

/// Order of runs in History
enum RunSortOrder: String, CaseIterable, Identifiable {
    case newest
    case oldest
    case longest
    case shortest
    case farthest
    case fastest
    case slowest
    case mostInZone
    
    var id: String { rawValue }
    
    /// Name in  menu
    var title: String {
        switch self {
        case .newest: return "Newest"
        case .oldest: return "Oldest"
        case .longest: return "Longest"
        case .shortest: return "Shortest"
        case .farthest: return "Farthest"
        case .fastest: return "Fastest pace"
        case .slowest: return "Slowest pace"
        case .mostInZone: return "Most time in zone"
        }
    }
}
