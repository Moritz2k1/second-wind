//
//  HistoryView.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 25.11.26.
//

import SwiftUI
import SwiftData
import Charts

/// Statistics and list of past runs
struct HistoryView: View {
    
    // All saved runs - newest first
    @Query(sort: \Run.startDate, order: .reverse) private var runs: [Run]
    
    // Calculations for stats and chart
    @State private var viewModel: HistoryViewModel = HistoryViewModel()

    /// Runs matching filter in selected order
    private var visibleRuns: [Run] {
        viewModel.visibleRuns(from: runs)
    }

    var body: some View {
        NavigationStack {
            Group {
                if runs.isEmpty {
                    emptyState
                } else {
                    content
                }
            }
            .screenBackground()
            // Own header instead of navigation bar
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Run.self) { run in
                RunDetailView(run: run)
            }
        }
    }
    
    private var content: some View {
        ScrollView {
            VStack(spacing: Spacing.large) {
                ScreenHeader(title: "History") {
                    filterMenu
                }
                statisticsGrid(viewModel.statistics(for: visibleRuns))
                weeklyChart(viewModel.weeklyDistance(for: visibleRuns))
                runList(visibleRuns)
            }
            .padding(.horizontal, Spacing.large)
            .padding(.vertical, Spacing.large)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
    
    private var emptyState: some View {
        ContentUnavailableView(
            "No runs yet",
            systemImage: "figure.run"
        )
    }

    // Filter and sort options, icon filled while filter is active
    private var filterMenu: some View {
        Menu {
            Picker("Strategy", selection: $viewModel.strategyFilter) {
                Text("All strategies").tag(nil as FeedbackStrategy?)

                ForEach(FeedbackStrategy.allCases) { strategy in
                    Text(strategy.title).tag(strategy as FeedbackStrategy?)
                }
            }

            Picker("Zone", selection: $viewModel.zoneFilter) {
                Text("All zones").tag(nil as Int?)

                ForEach(TrainingZone.targetZones) { zone in
                    Text(zone.name).tag(zone.id as Int?)
                }
            }

            Picker("Sort", selection: $viewModel.sortOrder) {
                ForEach(RunSortOrder.allCases) { order in
                    Text(order.title).tag(order)
                }
            }

            // Only shown while filter is active
            if viewModel.isFiltered {
                Button("Reset filters", role: .destructive) {
                    viewModel.strategyFilter = nil
                    viewModel.zoneFilter = nil
                }
            }
        } label: {
            Label("Filter: \(viewModel.sortOrder.title)", systemImage: viewModel.isFiltered ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                .font(.subheadline)
                .foregroundStyle(ColorToken.accent)
        }
    }
    
    private func statisticsGrid(_ statistics: RunStatistics) -> some View {
        Grid(horizontalSpacing: Spacing.medium, verticalSpacing: Spacing.medium) {
            GridRow {
                StatTile(
                    title: "Runs",
                    value: "\(statistics.runCount)",
                    systemImage: "figure.run"
                )
                
                StatTile(
                    title: "Distance",
                    value: "≈ \(RunFormat.distance(statistics.totalDistanceKm))",
                    unit: "km",
                    systemImage: "map"
                )
            }
            
            GridRow {
                StatTile(
                    title: "Time",
                    value: RunFormat.duration(statistics.totalDuration),
                    systemImage: "clock"
                )
                
                StatTile(
                    title: "In target zone",
                    value: RunFormat.percent(statistics.timeInZoneRatio),
                    systemImage: "target"
                )
            }
            
            GridRow {
                StatTile(
                    title: "Average pace",
                    value: RunFormat.pace(statistics.averagePaceSecondsPerKm),
                    unit: "/km",
                    systemImage: "speedometer"
                )
                // Spans both columns
                .gridCellColumns(2)
            }
        }
    }
    
    private func weeklyChart(_ weeks: [WeeklyDistance]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            Text("Distance per week")
                .font(.headline)
                .foregroundStyle(ColorToken.primaryText)
            
            Chart(weeks) { week in
                BarMark(
                    x: .value("Week", week.weekStart, unit: .weekOfYear),
                    y: .value("Distance", week.distanceKm)
                )
                .foregroundStyle(ColorToken.chartBar)
                .cornerRadius(Radius.chartBar)
            }
            
            // Date below each bar
            .chartXAxis {
                AxisMarks(values: .stride(by: .weekOfYear)) {
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                        .foregroundStyle(ColorToken.chartAxis)
                }
            }
            
            // Faint lines with km values on the right
            .chartYAxis {
                AxisMarks { value in
                    AxisGridLine()
                        .foregroundStyle(ColorToken.chartGrid)
                    
                    AxisValueLabel {
                        if let km = value.as(Double.self) {
                            Text("\(Int(km)) km")
                        }
                    }
                    .foregroundStyle(ColorToken.chartAxis)
                }
            }
            .frame(height: 160)
        }
        .cardStyle()
    }
    
    private func runList(_ runs: [Run]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            Text("Runs")
                .font(.headline)
                .foregroundStyle(ColorToken.primaryText)
            
            if runs.isEmpty {
                noMatchCard
            } else {
                LazyVStack(spacing: Spacing.medium) {
                    ForEach(runs) { run in
                        // Opens map and details
                        NavigationLink(value: run) {
                            RunRow(run: run)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // Filter active but no run matches
    private var noMatchCard: some View {
        VStack(spacing: Spacing.medium) {
            ContentUnavailableView(
                "No runs match this filter",
                systemImage: "line.3.horizontal.decrease.circle",
                description: Text("Try another strategy or zone")
            )

            Button("Reset filters") {
                viewModel.strategyFilter = nil
                viewModel.zoneFilter = nil
            }
            .buttonStyle(.secondary)
        }
        .cardStyle()
    }
}

#Preview("With runs") {
    HistoryView()
        .modelContainer(.preview)
}

#Preview("Empty") {
    HistoryView()
        .modelContainer(for: Run.self, inMemory: true)
}
