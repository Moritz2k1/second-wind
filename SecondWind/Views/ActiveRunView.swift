//
//  ActiveRunView.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 26.11.26.
//

import SwiftUI
import SwiftData

/// Full screen during run
struct ActiveRunView: View {
    
    // Same run as on Home
    let runViewModel: RunViewModel
    
    // Database for saving finished run
    @Environment(\.modelContext) private var modelContext
    
    // Asks before ending, prevents accidental taps
    @State private var showsEndConfirmation: Bool = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.large) {
                header
                heartRateSection
                statsRow
                distanceRow
                hrvRow
                zoneProgress
            }
            .padding(.horizontal, Spacing.large)
            .padding(.top, Spacing.large)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            controls
                .padding(Spacing.large)
        }
        .screenBackground()
        
        // Asks before ending, shown from bottom
        .confirmationDialog("End run?", isPresented: $showsEndConfirmation, titleVisibility: .visible) {
            Button("End and save") {
                runViewModel.end(saveTo: modelContext)
            }
            
            Button("Keep running", role: .cancel) { }
        } message: {
            Text("Runs shorter than \(RunFormat.duration(Configuration.minimumRunDuration)) are not saved")
        }
    }
    
    private var header: some View {
        ScreenHeader(
            title: "Run",
            subtitle: runViewModel.state == .paused ? "Paused" : nil
        ) {
            VStack(spacing: Spacing.small) {
                if let zone = runViewModel.targetZone {
                    ZoneBadge(zone: zone)
                }
                
                // Personal bpm range of selected zone and strategy
                if let range = runViewModel.targetRangeText {
                    Text("Target \(range) · \(strategyText)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(ColorToken.secondaryText)
                        .contentTransition(.numericText())
                        .animation(.default, value: runViewModel.zoneShift)
                }
            }
        }
    }
    
    // Dynamic shows how far zone moved
    private var strategyText: String {
        switch runViewModel.strategy {
        case .static: return "Static"
        case .dynamic: return "Dynamic \(RunFormat.zoneShift(runViewModel.zoneShift))"
        }
    }
    
    private var heartRateSection: some View {
        VStack(spacing: Spacing.small) {
            MetricTile(title: "Heart rate", value: heartRateText, unit: "bpm")
            zoneStatus
        }
    }
    
    private var heartRateText: String {
        runViewModel.heartRate > 0 ? "\(runViewModel.heartRate)" : "--"
    }
    
    // In zone, or how far off and in which direction
    private var zoneStatus: some View {
        Label(runViewModel.zoneStatus.text, systemImage: runViewModel.zoneStatus.systemImage)
            .font(.subheadline.monospacedDigit())
            .foregroundStyle(runViewModel.isInTargetZone ? ColorToken.zoneStatusInside : ColorToken.zoneStatusOutside)
    }
    
    private var statsRow: some View {
        HStack(spacing: Spacing.medium) {
            StatTile(
                title: "Time",
                value: RunFormat.clock(runViewModel.elapsed),
                systemImage: "clock"
            )
            
            StatTile(
                title: "In zone",
                value: RunFormat.percent(runViewModel.timeInZoneRatio),
                systemImage: "target"
            )
        }
    }
    
    // Distance so far and pace of last seconds
    private var distanceRow: some View {
        HStack(spacing: Spacing.medium) {
            StatTile(
                title: "Distance",
                value: "≈ \(RunFormat.distance(runViewModel.distanceKm))",
                unit: "km",
                systemImage: "map"
            )
            
            StatTile(
                title: "Pace",
                value: RunFormat.pace(runViewModel.currentPaceSecondsPerKm),
                unit: "/km",
                systemImage: "speedometer"
            )
        }
    }
    
    // Heart rate variability, shown after 1–2 min
    private var hrvRow: some View {
        HStack(spacing: Spacing.medium) {
            StatTile(
                title: "DFA α1",
                value: RunFormat.alpha1(runViewModel.alpha1),
                systemImage: "waveform.path.ecg"
            )
            
            StatTile(
                title: "RMSSD",
                value: RunFormat.rmssd(runViewModel.rmssd),
                unit: "ms",
                systemImage: "heart.text.square"
            )
        }
    }
    
    private var controls: some View {
        VStack(spacing: Spacing.medium) {
            if runViewModel.state == .paused {
                Button("Resume") { runViewModel.resume() }
                    .buttonStyle(.primary)
            } else {
                Button("Pause") { runViewModel.pause() }
                    .buttonStyle(.primary)
            }
            
            Button("End run") { showsEndConfirmation = true }
                .buttonStyle(.secondary)
        }
    }
    
    @ViewBuilder
    private var zoneProgress: some View {
        if let zone = runViewModel.targetZone {
            ZoneProgressBar(
                value: runViewModel.timeInZoneRatio,
                color: Color.zoneColor(zoneId: zone.id)
            )
        }
    }
}

#Preview {
    ActiveRunView(runViewModel: RunViewModel())
        .modelContainer(for: Run.self, inMemory: true)
}
