//
//  ZoneStatus.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 14.12.26.
//

import Foundation

/// Heart rate compared to target zone
nonisolated enum ZoneStatus: Codable, Hashable {
    case noSignal
    case below(by: Int)
    case inZone
    case above(by: Int)
}

extension ZoneStatus {
    
    var isInZone: Bool {
        if case .inZone = self {
            return true
        }
        return false
    }
    
    var text: String {
        switch self {
        case .noSignal: return "Waiting for heart rate"
        case .below(by: let bpm): return "\(bpm) bpm below zone"
        case .inZone: return "In target zone"
        case .above(by: let bpm): return "\(bpm) bpm above zone"
        }
    }
    
    var systemImage: String {
        switch self {
        case .noSignal: return "heart.slash"
        case .below: return "arrow.up.circle.fill"
        case .inZone: return "checkmark.circle.fill"
        case .above: return "arrow.down.circle.fill"
        }
    }
}
