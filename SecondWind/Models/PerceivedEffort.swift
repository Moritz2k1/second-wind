//
//  PerceivedEffort.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 27.12.26.
//

import Foundation

/// How hard run felt - rated after run
enum PerceivedEffort: String, Codable, CaseIterable, Identifiable {
    
    case easy
    case moderate
    case hard
    
    var id: String { rawValue }
    
    /// Name shown in app
    var title: String {
        switch self {
        case .easy: return "Easy"
        case .moderate: return "Moderate"
        case .hard: return "Hard"
        }
    }
    
    /// Emoji shown on button
    var emoji: String {
        switch self {
        case .easy: return "😌"
        case .moderate: return "😮‍💨"
        case .hard: return "🥵"
        }
    }
}
