//
//  RunViewModel.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 25.11.26.
//

import Foundation
import Observation
import SwiftData
import CoreLocation

/// Phase of current run
enum RunState {
    case idle
    case active
    case paused
}

/// Distance reported by tracker
private struct DistancePiece {
    let date: Date
    let meters: Double
}

@Observable
class RunViewModel {
    
    // Choices before start
    var targetZoneId: Int = 2
    var strategy: FeedbackStrategy = .static
    
    // Only changed by start, pause, resume and end
    private(set) var state: RunState = .idle
    
    // When run was started
    private(set) var startDate: Date? = nil
    
    // Run time without pauses
    private(set) var elapsed: TimeInterval = 0
    
    // Time collected before last pause
    private var accumulated: TimeInterval = 0
    
    // Start of current active part
    private var activeSince: Date? = nil
    
    // Updates elapsed every second
    private var timerTask: Task<Void , Never>? = nil
    
    // Latest heart rate from chest strap
    private(set) var heartRate: Int = 0
    
    // Time spent in target zone
    private(set) var timeInTargetZone: TimeInterval = 0
    
    // Last time zone time was counted
    private var lastZoneCheck: Date? = nil
    
    // When strap sent last value
    private var lastHeartRateDate: Date? = nil
    
    // Needed for zone boundaries in bpm
    private var maxHeartRate: Int = 0
    
    // Meters run so far, without pauses
    private(set) var distanceMeters: Double = 0
    
    // Pieces of last seconds for current pace
    private var recentPieces: [DistancePiece] = []
    
    // Measures distance with GPS
    private var distanceTracker: DistanceTracker? = nil
    
    // Speaks "Faster" or "Slower" when outside target zone
    private let feedback: Feedback = Feedback()
    
    // No feedback before this moment, set on start and resume
    private var feedbackQuietUntil: Date = .distantPast
    
    // Set on start from user settings
    private var isFeedbackEnabled: Bool = true
    
    // Heart rate is logged now and then, not every second
    private var lastHeartRateLog: Date = .distantPast
    
    // RR intervals since start or resume in ms
    private var hrvIntervals: [Double] = []
    
    // Latest HRV values, nil until window is full
    private(set) var alpha1: Double? = nil
    private(set) var rmssd: Double? = nil
    
    // Last HRV calculation
    private var lastHRVUpdate: Date = .distantPast
    
    // Zone shift in bpm - always 0 for static
    private(set) var zoneShift: Int = 0
    
    // GPS positions of run
    private var route: [RoutePoint] = []
    
    // Active part of run
    private var routeSegment: Int = 0
    
    // Widget during run
    private let liveActivity: RunActivity = RunActivity()
    
    /// Zone matching selected id
    var targetZone: TrainingZone? {
        for zone in TrainingZone.zones {
            if zone.id == targetZoneId {
                return zone
            }
        }
        
        return nil
    }
    
    /// Lowest bpm of target zone, shifted in dynamic runs
    var targetMinHR: Int? {
        guard let targetZone, maxHeartRate > 0 else { return nil }
        return targetZone.calcMinHR(userMaxHR: maxHeartRate) + zoneShift
    }

    /// Highest bpm of target zone, shifted in dynamic runs
    var targetMaxHR: Int? {
        guard let targetZone, maxHeartRate > 0 else { return nil }
        return targetZone.calcMaxHR(userMaxHR: maxHeartRate) + zoneShift
    }

    /// True if current heart rate is inside target zone
    var isInTargetZone: Bool {
        guard let targetMinHR, let targetMaxHR, heartRate > 0 else { return false }
        return heartRate >= targetMinHR && heartRate <= targetMaxHR
    }

    /// nil without zone or max heart rate
    var targetRangeText: String? {
        guard let targetMinHR, let targetMaxHR else { return nil }
        return "\(targetMinHR)–\(targetMaxHR) bpm"
    }

    /// In zone or how many bpm away from it
    var zoneStatus: ZoneStatus {
        guard let targetMinHR, let targetMaxHR, heartRate > 0 else { return .noSignal }
        
        if heartRate < targetMinHR {
            return .below(by: targetMinHR - heartRate)
        }
        
        if heartRate > targetMaxHR {
            return .above(by: heartRate - targetMaxHR)
        }
        
        return .inZone
    }
    
    /// Share of run in target zone so far
    var timeInZoneRatio: Double {
        guard elapsed > 0 else { return 0 }
        return min(timeInTargetZone / elapsed, 1)
    }
    
    /// True while run screen should be shown
    var isRunning: Bool {
        state != .idle
    }
    
    /// Distance in km - for screen and saving
    var distanceKm: Double {
        distanceMeters / 1000
    }
    
    /// Seconds per km since start
    var averagePaceSecondsPerKm: TimeInterval? {
        guard distanceMeters >= Configuration.minimumPaceDistance else { return nil }
        return elapsed / distanceKm
    }
    
    /// Seconds per km over last seconds
    var currentPaceSecondsPerKm: TimeInterval? {
        guard let activeSince else { return nil }
        
        // Only pieces inside window count
        let windowStart: Date = Date.now.addingTimeInterval(-Configuration.paceWindow)
        var meters: Double = 0
        
        for piece in recentPieces {
            if piece.date >= windowStart {
                meters += piece.meters
            }
        }
        
        guard meters >= Configuration.minimumPaceDistance else { return nil }
        
        // Shorter window right after start or resume
        let seconds: TimeInterval = min(Configuration.paceWindow, Date.now.timeIntervalSince(activeSince))
        
        return seconds / (meters / 1000)
    }
    
    /// Current values for widget
    private var activityState: RunActivityAttributes.ContentState {
        RunActivityAttributes.ContentState(
            heartRate: heartRate,
            zoneStatus: zoneStatus,
            distanceKm: distanceKm,
            paceSecondsPerKm: currentPaceSecondsPerKm,
            timeInZoneRatio: timeInZoneRatio,
            isPaused: state == .paused,
            targetRange: targetRangeText ?? "--",
            zoneShift: zoneShift
        )
    }
    
    /// Starts new run with selected type and zone
    func start(maxHeartRate: Int, feedbackSettings: FeedbackSettings) {
        guard state == .idle else { return }
        
        // Fresh values for new run
        startDate = .now
        self.maxHeartRate = maxHeartRate
        isFeedbackEnabled = feedbackSettings.isEnabled
        feedback.interval = feedbackSettings.interval
        accumulated = 0
        elapsed = 0
        activeSince = .now
        timeInTargetZone = 0
        lastZoneCheck = .now
        lastHeartRateDate = nil
        lastHeartRateLog = .distantPast
        distanceMeters = 0
        recentPieces = []
        hrvIntervals = []
        alpha1 = nil
        rmssd = nil
        lastHRVUpdate = .distantPast
        zoneShift = 0
        route = []
        routeSegment = 0
        
        // Warm up, length chosen in Profile
        feedbackQuietUntil = Date.now.addingTimeInterval(feedbackSettings.warmup)
        
        // Tracker reports every new piece of distance
        distanceTracker = makeTracker()
        distanceTracker?.onDistanceChange = { [weak self] meters in
            self?.addDistance(meters)
        }
        
        // Tracker reports every accepted position for map
        distanceTracker?.onLocation = { [weak self] location in
            self?.addRoutePoint(location)
        }
        distanceTracker?.start()
        
        state = .active
        startTimer()
        
        if let targetZone {
            liveActivity.start(
                attributes: RunActivityAttributes(
                    zoneId: targetZone.id,
                    zoneName: targetZone.name,
                    zoneTitle: targetZone.title
                ),
                state: activityState
            )
        }
        
        AppLog.shared.add(
            "Run started: zone \(targetZoneId), \(strategy.title), max HR \(maxHeartRate), feedback \(isFeedbackEnabled ? "on" : "off"), every \(RunFormat.setting(feedbackSettings.interval)), quiet at start \(RunFormat.setting(feedbackSettings.warmup))",
            category: .run
        )
    }
    
    /// Pauses run
    func pause() {
        guard state == .active else { return }
        
        // Keep time run so far
        updateElapsed()
        updateZoneTime()
        accumulated = elapsed
        activeSince = nil
        lastZoneCheck = nil
        distanceTracker?.stop()
        recentPieces = []
        feedback.stop()
        state = .paused
        stopTimer()
        
        liveActivity.update(activityState, force: true)
        
        AppLog.shared.add("Run paused at \(RunFormat.clock(elapsed))", category: .run)
    }
    
    /// Continues paused run
    func resume() {
        guard state == .paused else { return }
        
        // New active part starts now
        activeSince = .now
        lastZoneCheck = .now
        
        // Beats before pause would join beats after resume
        hrvIntervals = []
        alpha1 = nil
        rmssd = nil
        
        routeSegment += 1
        
        // Starts fresh, distance during pause isn't counted
        distanceTracker?.start()
        
        // Short grace period
        let pauseEnd: Date = Date.now.addingTimeInterval(Configuration.feedbackResume)
        feedbackQuietUntil = max(feedbackQuietUntil, pauseEnd)
        
        state = .active
        startTimer()
        
        liveActivity.update(activityState, force: true)
        
        AppLog.shared.add("Run resumed", category: .run)
    }
    
    /// Finishes run
    func end(saveTo context: ModelContext) {
        guard state != .idle else { return }
        
        // Last update
        updateElapsed()
        updateZoneTime()
        lastZoneCheck = nil
        activeSince = nil
        distanceTracker?.stop()
        distanceTracker = nil
        feedback.stop()
        state = .idle
        stopTimer()
        
        liveActivity.end()
        
        let summary: String = "\(RunFormat.clock(elapsed)), \(RunFormat.distance(distanceKm)) km, \(RunFormat.percent(timeInZoneRatio)) in zone"
        
        // Too short runs are dropped
        guard let run = makeRun() else {
            AppLog.shared.add("Run ended, too short to save: \(summary)", category: .run)
            return
        }
        
        context.insert(run)
        try? context.save()
        AppLog.shared.add("Run ended and saved: \(summary)", category: .run)
    }
    
    /// Called by service whenever strap sends new value
    func update(heartRate: Int) {
        // Count time since last value, with heart rate that was valid in between
        updateZoneTime()
        
        self.heartRate = heartRate
        lastHeartRateDate = .now
        logHeartRateIfDue()
        
        // Only during active run
        if isFeedbackEnabled, state == .active, Date.now >= feedbackQuietUntil, let targetMinHR, let targetMaxHR {
            feedback.evaluate(currentHR: heartRate, zoneMin: targetMinHR, zoneMax: targetMaxHR)
        }
    }
    
    /// Called by service whenever strap sends RR intervals
    func update(rrIntervals: [Double]) {
        guard state == .active else { return }
        hrvIntervals.append(contentsOf: rrIntervals)
    }
    
    /// Writes heart rate to log every few seconds during run, shows if data arrives while locked
    private func logHeartRateIfDue() {
        guard state == .active, Date.now.timeIntervalSince(lastHeartRateLog) >= Configuration.heartRateLogInterval else { return }
        
        lastHeartRateLog = .now
        
        let quiet: Bool = Date.now < feedbackQuietUntil
        AppLog.shared.add(
            "Heart rate \(heartRate) bpm, α1 \(RunFormat.alpha1(alpha1)), RMSSD \(RunFormat.rmssd(rmssd)) ms, \(isInTargetZone ? "in" : "outside") zone\(quiet ? ", feedback still quiet" : "") (\(AppLog.appState))",
            category: .run
        )
    }
    
    /// Calls tick every second until stopped
    private func startTimer() {
        timerTask?.cancel()
        
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                self?.tick()
            }
        }
    }
    
    /// Stops timer
    private func stopTimer() {
        timerTask?.cancel()
        timerTask = nil
    }
    
    /// Runs every second while active, only updates screen
    private func tick() {
        updateElapsed()
        clearStaleHeartRate()
        updateHRVIfDue()
        liveActivity.update(activityState)
    }
    
    /// Shows "--" instead of old value when strap stopped sending
    private func clearStaleHeartRate() {
        guard let lastHeartRateDate else { return }
        
        if Date.now.timeIntervalSince(lastHeartRateDate) > Configuration.heartRateTimeout {
            heartRate = 0
        }
    }
    
    /// Recalculates HRV every few seconds
    private func updateHRVIfDue() {
        guard Date.now.timeIntervalSince(lastHRVUpdate) >= Configuration.hrvUpdateInterval else { return }
        lastHRVUpdate = .now
        
        // No signal, old values would be misleading
        guard heartRate > 0 else {
            alpha1 = nil
            rmssd = nil
            return
        }
        
        alpha1 = HRVCalculator.currentAlpha1(hrvIntervals)
        rmssd = HRVCalculator.currentRMSSD(hrvIntervals)
        
        // Only dynamic runs adjust zones
        guard strategy == .dynamic, let alpha1, maxHeartRate > 0 else { return }

        let newShift: Int = ZoneAdjuster.nextShift(current: zoneShift, alpha1: alpha1, heartRate: heartRate, maxHeartRate: maxHeartRate)

        if newShift != zoneShift {
            zoneShift = newShift
            AppLog.shared.add("Zone shifted to \(newShift) bpm at α1 \(RunFormat.alpha1(alpha1)), \(heartRate) bpm", category: .run)
        }
    }
    
    /// Run time = time before pause + time since resume
    private func updateElapsed() {
        guard let activeSince else { return }
        elapsed = accumulated + Date.now.timeIntervalSince(activeSince)
    }
    
    /// Adds time since last check if heart rate was in target zone
    private func updateZoneTime() {
        guard let lastZoneCheck else { return }
        
        let now: Date = .now
        let gap: TimeInterval = now.timeIntervalSince(lastZoneCheck)
        
        // Long gap means no data from strap, heart rate unknown in between
        if isInTargetZone && gap <= Configuration.heartRateTimeout {
            timeInTargetZone += gap
        }
        
        self.lastZoneCheck = now
    }
    
    /// Turns current session into run that can be saved
    private func makeRun() -> Run? {
        guard let startDate, elapsed >= Configuration.minimumRunDuration else { return nil }
        
        return Run(
            startDate: startDate,
            duration: elapsed,
            distanceKm: distanceKm,
            targetZoneId: targetZoneId,
            timeInTargetZone: timeInTargetZone,
            strategy: strategy,
            route: route
        )
    }
    
    /// Called by tracker with meters moved since last call
    private func addDistance(_ meters: Double) {
        // Pieces arriving during pause don't count
        guard state == .active else { return }
        
        distanceMeters += meters
        recentPieces.append(DistancePiece(date: .now, meters: meters))
        removeOldPieces()
    }
    
    /// Only pieces inside pace window
    private func removeOldPieces() {
        let windowStart: Date = Date.now.addingTimeInterval(-Configuration.paceWindow)
        var kept: [DistancePiece] = []
        
        for piece in recentPieces {
            if piece.date >= windowStart {
                kept.append(piece)
            }
        }
        
        recentPieces = kept
    }
    
    /// Distance from GPS
    private func makeTracker() -> DistanceTracker {
        GPSDistanceTracker()
    }
    
    /// Called by tracker with every accepted position
    private func addRoutePoint(_ location: CLLocation) {
        
        // Position arriving during pause do not count
        guard state == .active else { return }
        
        let point: RoutePoint = RoutePoint(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            timestamp: location.timestamp,
            segment: routeSegment
        )
        
        route.append(point)
    }
}
