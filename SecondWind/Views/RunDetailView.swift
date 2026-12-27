//
//  RunDetailView.swift
//  SecondWind
//
//  Created by Moritz Gutschi on 27.12.26.
//

import SwiftUI
import MapKit

/// Map and stats of one past run
struct RunDetailView: View {

    let run: Run

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.large) {
                ScreenHeader(title: "Run", subtitle: dateText)
                routeSection
                statsGrid
                zoneCard
            }
            .padding(.horizontal, Spacing.large)
            .padding(.bottom, Spacing.large)
        }
        .scrollBounceBehavior(.basedOnSize)
        .screenBackground()
        .navigationBarTitleDisplayMode(.inline)
    }

    // e.g. Monday, 23 Nov 2026, 14:06
    private var dateText: String {
        run.startDate.formatted(.dateTime.weekday(.wide).day().month(.abbreviated).year().hour().minute())
    }

    // One line per active part, no line across pauses
    private var segments: [[CLLocationCoordinate2D]] {
        var result: [[CLLocationCoordinate2D]] = []
        var currentSegment: Int? = nil

        for point in run.route {
            if point.segment != currentSegment {
                result.append([])
                currentSegment = point.segment
            }

            result[result.count - 1].append(point.coordinate)
        }

        return result
    }

    @ViewBuilder
    private var routeSection: some View {
        if run.route.isEmpty {
            noRouteCard
        } else {
            routeMap
        }
    }

    private var routeMap: some View {
        // Automatic position fits whole route
        Map(initialPosition: .automatic) {
            ForEach(Array(segments.enumerated()), id: \.offset) { _, coordinates in
                MapPolyline(coordinates: coordinates)
                    .stroke(
                        ColorToken.routeLine,
                        style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
                    )
            }

            if let first = run.route.first {
                Annotation("Start", coordinate: first.coordinate) {
                    routeMarker(color: ColorToken.routeStart)
                }
                .annotationTitles(.hidden)
            }

            if let last = run.route.last {
                Annotation("Finish", coordinate: last.coordinate) {
                    routeMarker(color: ColorToken.routeEnd)
                }
                .annotationTitles(.hidden)
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .frame(height: 320)
        .clipShape(RoundedRectangle(cornerRadius: Radius.card))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.card)
                .stroke(ColorToken.cardBorder, lineWidth: 1)
        )
    }

    // Dot with white border, like start and finish in running apps
    private func routeMarker(color: Color) -> some View {
        Circle()
            .fill(color)
            .frame(width: 16, height: 16)
            .overlay(
                Circle()
                    .stroke(ColorToken.routeMarkerBorder, lineWidth: 3)
            )
    }

    private var noRouteCard: some View {
        ContentUnavailableView(
            "No route recorded",
            systemImage: "map",
            description: Text("Only runs recorded after route tracking was added show a map")
        )
        .frame(maxWidth: .infinity)
        .cardStyle()
    }

    private var statsGrid: some View {
        Grid(horizontalSpacing: Spacing.medium, verticalSpacing: Spacing.medium) {
            GridRow {
                StatTile(
                    title: "Time",
                    value: RunFormat.clock(run.duration),
                    systemImage: "clock"
                )

                StatTile(
                    title: "Distance",
                    value: "≈ \(RunFormat.distance(run.distanceKm))",
                    unit: "km",
                    systemImage: "map"
                )
            }

            GridRow {
                StatTile(
                    title: "Average pace",
                    value: RunFormat.pace(run.paceSecondsPerKm),
                    unit: "/km",
                    systemImage: "speedometer"
                )

                StatTile(
                    title: "In zone",
                    value: RunFormat.percent(run.timeInZoneRatio),
                    systemImage: "target"
                )
            }
        }
    }

    @ViewBuilder
    private var zoneCard: some View {
        if let zone = run.targetZone {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                HStack {
                    ZoneBadge(zone: zone)

                    Spacer()

                    Label(run.strategy.title, systemImage: strategyIcon)
                        .font(.subheadline)
                        .foregroundStyle(ColorToken.secondaryText)
                }

                ZoneProgressBar(
                    value: run.timeInZoneRatio,
                    color: Color.zoneColor(zoneId: zone.id)
                )

                Text("\(RunFormat.duration(run.timeInTargetZone)) of \(RunFormat.duration(run.duration)) in target zone")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(ColorToken.secondaryText)
            }
            .cardStyle()
        }
    }

    private var strategyIcon: String {
        switch run.strategy {
        case .static: return "lock"
        case .dynamic: return "waveform.path.ecg"
        }
    }
}

#if DEBUG
#Preview("With route") {
    NavigationStack {
        RunDetailView(run: Run.samples[0])
    }
}

#Preview("No route") {
    NavigationStack {
        RunDetailView(run: Run.samples[1])
    }
}
#endif
