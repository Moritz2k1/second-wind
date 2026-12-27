//
//  RunSamples.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 24.11.26.
//

// Only compiled in debug builds
#if DEBUG
import Foundation
import SwiftData

// Sample Data
extension Run {
    
    /// Example runs for previews, spread over the last weeks
    static var samples: [Run] {
        let now: Date = .now
        
    // (days ago, minutes, target zone, share in zone)
        let examples: [(Int, Double, Int, Double)] = [
            (1, 45, 2, 0.82),
            (3, 30, 2, 0.91),
            (5, 60, 2, 0.74),
            (9, 35, 3, 0.66),
            (12, 75, 2, 0.88),
            (16, 40, 3, 0.58),
            (20, 30, 2, 0.95),
            (27, 50, 2, 0.71),
            (34, 45, 2, 0.79)
        ]
        
        var runs: [Run] = []
        
        for (index, (daysAgo, minutes, zoneId, inZone)) in examples.enumerated() {
            let start: Date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            let duration: TimeInterval = minutes * 60
                    
            runs.append(Run(
                startDate: start,
                duration: duration,
                // Pace of about 6:00 min/km
                distanceKm: duration / 360,
                targetZoneId: zoneId,
                timeInTargetZone: duration * inZone,
                strategy: index % 2 == 0 ? .static : .dynamic,
                route: index == 0 ? sampleRoute(start: start) : []
            ))
        }
        return runs
    }
    
    /// Loop around a park with pause
    static func sampleRoute(start: Date) -> [RoutePoint] {
        let center: (latitude: Double, longitude: Double) = (51.5073, -0.1657)
        let pointCount: Int = 400
        var points: [RoutePoint] = []
        
        for index in 0..<pointCount {
            let angle: Double = Double(index) / Double(pointCount) * 1.8 * .pi
            
            // Wobble makes loop look like real path
            let wobble: Double = 1 + 0.08 * sin(angle * 5)
            
            points.append(RoutePoint(
                latitude: center.latitude + 0.006 * wobble * sin(angle),
                longitude: center.longitude + 0.011 * wobble * cos(angle),
                timestamp: start.addingTimeInterval(Double(index) * 6),
                // Pause halfway
                segment: index < pointCount / 2 ? 0 : 1
            ))
        }
        
        // Gap where runner paused
        points.removeSubrange(pointCount / 2..<pointCount / 2 + 12)
        
        return points
    }
}

extension ModelContainer {
    
    /// In-memory container filled with sample runs
    static var preview: ModelContainer {
        do {
            let config: ModelConfiguration = ModelConfiguration(isStoredInMemoryOnly: true)
            let container: ModelContainer = try ModelContainer(for: Run.self, configurations: config)
            
            for run in Run.samples {
                container.mainContext.insert(run)
            }
            
            return container
        } catch {
            fatalError("Could not create preview container: \(error)")
        }
    }
}

#endif
