//
//  Configuration.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 31.10.26.
//

import Foundation

struct Configuration {
    
    // BLE Supported Devices
    static let supportedDevices: [String] = ["Polar"]
    
    // Define Feedback Interval in Seconds
    static let feedbackInterval: TimeInterval = 30
    
    // Shorter runs are not saved
    static let minimumRunDuration: TimeInterval = 60
    
    // No new heart rate for given duration
    static let heartRateTimeout: TimeInterval = 5
    
    // Ignored if less than
    static let gpsMaxAccuracy: Double = 20
    
    // Smaller steps = GPS noise
    static let gpsMinStep: Double = 3
    
    // Faster jumps = GPS errors
    static let maxRunningSpeed: Double = 10
    
    // Current pace updates
    static let paceWindow: TimeInterval = 30
    
    // Min pace distance for updates
    static let minimumPaceDistance: Double = 20
    
    // No feedback at start of run - 2 minutes to warm up
    static let feedbackWarmup: TimeInterval = 120
    
    // No feedback right after resume - 30 seconds
    static let feedbackResume: TimeInterval = 30
    
    // Toggle audio feedback - name under which setting is stored
    static let audioFeedbackKey: String = "audioFeedbackEnabled"
    
    // Set custom feedback and warmup interval
    static let feedbackIntervalKey: String = "feedbackInterval"
    static let feedbackWarmupKey: String = "feedbackWarmup"
    
    // Choices in Profile
    static let feedbackIntervalOptions: [TimeInterval] = [30, 60, 120]
    static let feedbackWarmupOptions: [TimeInterval] = [30, 60, 120]
    
    // If audio could not start, try again after this many seconds
    static let feedbackRetryDelay: TimeInterval = 5
    
    // Audio session is released at the latest after this, even if speech got stuck
    static let speechTimeout: TimeInterval = 5
    
    // How often heart rate is written to the log during a run
    static let heartRateLogInterval: TimeInterval = 30
    
    // Older log entries are removed
    static let maxLogEntries: Int = 500
    
    // Allowed values for own max heart rate (bpm)
    static let customMaxHeartRateRange: ClosedRange<Int> = 120...230
    
    // Zones that can be picked as target
    static let targetZoneIds: ClosedRange<Int> = 2...4
    
    // Vibrations per message when no headphones connected
    static let vibrationsFaster: Int = 3
    static let vibrationsSlower: Int = 1
    
    // Time between vibrations
    static let vibrationsGap: TimeInterval = 0.8
    
    // Widget updates
    static let liveActivityInterval: TimeInterval = 5
    
    // RR intervals outside of specified range
    static let rrValidRange: ClosedRange<Double> = 250...2000
    
    // Max deviation fro median of neighbours
    static let rrMaxDeviation: Double = 0.2
    
    // Neighbours on each side used for comparison
    static let rrNeighbourCount: Int = 2
    
    // Min neighbours needed to check an interval
    static let rrMinNeighbours: Int = 3
    
    // RMSSD (short-term HRV) window in seconds
    static let rmssdWindow: TimeInterval = 60
    
    // DFA-α1 window in seconds
    static let dfaWindow: TimeInterval = 120

    // Box sizes in beats
    static let dfaBoxSizes: ClosedRange<Int> = 4...16

    // Min intervals for DFA-α1
    static let dfaMinIntervals: Int = 100

    // Max artifact share for DFA-α1 - 0.05 = 5 %
    static let dfaMaxArtifactRate: Double = 0.05
    
    // HRV recalculation during run in seconds
    static let hrvUpdateInterval: TimeInterval = 5
    
    // DFA-α1 at aerobic threshold
    static let alpha1Threshold: Double = 0.75

    // No zone change around this threshold
    static let alpha1Margin: Double = 0.05

    // Assumed aerobic threshold in % of max HR - start of zone 3
    static let aerobicThresholdPercent: Double = 0.82

    // Zone shift per HRV update in bpm
    static let zoneShiftStep: Int = 1

    // Max zone shift in both directions in bpm
    static let maxZoneShift: Int = 10
}
