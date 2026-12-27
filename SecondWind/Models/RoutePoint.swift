//
//  RoutePoint.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 27.12.26.
//

import Foundation
import CoreLocation

/// One GPS position of a run
struct RoutePoint: Codable {
    
    let latitude: Double
    let longitude: Double
    let timestamp: Date
    
    // Active part of run
    let segment: Int
    
    /// Position for map
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
