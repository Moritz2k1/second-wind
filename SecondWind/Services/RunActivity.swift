//
//  RunLiveActivity.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 14.12.26.
//

import ActivityKit
import Foundation

/// Shows current run on lock screen and in dynamic island
class RunActivity {
    
    // Widget of current run
    private var activity: Activity<RunActivityAttributes>? = nil
    
    // When last update was sent
    private var lastUpdate: Date = .distantPast
    
    // Values of last update
    private var lastState: RunActivityAttributes.ContentState? = nil
    
    /// Shows widget when run starts
    func start(attributes: RunActivityAttributes, state: RunActivityAttributes.ContentState) {
        
        // Can be turned off in settings
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            AppLog.shared.add("Live Activities are turned off", category: .run)
            return
        }
        
        endAll()
        
        do {
            activity = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: nil)
            )
            lastUpdate = .now
            lastState = state
        } catch {
            AppLog.shared.add(
                "Live Activity could not start: \(error.localizedDescription)",
                category: .run
            )
        }
    }
    
    func update(_ state: RunActivityAttributes.ContentState, force: Bool = false) {
        guard let activity else { return }
        
        let zoneChanged: Bool = state.zoneStatus.isInZone != lastState?.zoneStatus.isInZone
        let rangeChanged: Bool = state.targetRange != lastState?.targetRange
        let isDue: Bool = Date.now.timeIntervalSince(lastUpdate) >= Configuration.liveActivityInterval
        
        guard force || zoneChanged || rangeChanged || isDue else { return }
        
        lastUpdate = .now
        lastState = state
        
        Task {
            await activity.update(ActivityContent(state: state, staleDate: nil))
        }
    }
    
    /// Removes widget
    func end() {
        activity = nil
        lastState = nil
        endAll()
    }
    
    /// Ends every widget of this app
    private func endAll() {
        for i in Activity<RunActivityAttributes>.activities {
            Task {
                await i.end(nil, dismissalPolicy: .immediate)
            }
        }
    }
}
