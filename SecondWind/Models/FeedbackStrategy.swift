//
//  FeedbackStrategy.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 27.12.26.
//

import Foundation

/// How target zone is set during run
enum FeedbackStrategy: String, Codable, CaseIterable, Identifiable {
    
    // Fixed % of max heart rate
    case `static`
    
    // Adjusted during run
    case dynamic
    
    var id: String { rawValue }
    
    /// Name shown in app
    var title: String {
        switch self {
        case .static: return "Static"
        case .dynamic: return "Dynamic"
        }
    }
}
