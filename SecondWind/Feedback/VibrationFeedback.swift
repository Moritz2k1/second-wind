//
//  VibrationFeedback.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 12.12.26.
//

import AudioToolbox

/// Vibrates phone
class VibrationFeedback {
    
    // Pattern currently playing
    private var task: Task<Void, Never>? = nil
    
    /// Vibrates given number of times
    func play(times: Int) {
        task?.cancel()
        
        task = Task {
            for i in 0..<times {
                // Wait before every vibration except first
                if i > 0 {
                    try? await Task.sleep(for: .seconds(Configuration.vibrationsGap))
                }
                
                // Run paused or ended
                guard !Task.isCancelled else { return }
                AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
            }
        }
    }
    
    /// Stops remaining vibrations of pattern
    func stop() {
        task?.cancel()
        task = nil
    }
}
