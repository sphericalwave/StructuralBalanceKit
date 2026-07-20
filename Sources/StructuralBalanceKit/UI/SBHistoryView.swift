//
//  SBHistoryView.swift
//  StructuralBalanceKit
//
//  Lightweight trend view: weak-link count over time and the McGill L/R
//  asymmetry — the metric most worth watching for a grappler.
//

import SwiftUI
import Charts

struct SBHistoryView: View {
    let history: [AssessmentSnapshot]

    private struct Point: Identifiable {
        let id = UUID()
        let date: Date
        let weakLinks: Int
        let asymmetry: Double?   // fraction, nil when unmeasured
    }

    private var points: [Point] {
        history.sorted { $0.date < $1.date }.map { snap in
            let lifts = ReferenceLifts(bodyweight: snap.bodyweight, backSquat: snap.backSquat,
                                       bench: snap.bench, closeGripBench: snap.closeGrip)
            let results = BalanceEngine.evaluateAll(StandardsCatalog.poliquin,
                                                    actuals: snap.poliquinActuals, lifts: lifts)
            let count = BalanceEngine.weakLinks(results).count
            let mc = BalanceEngine.mcgill(McGillTimes(
                backExtension: snap.mcgill["ext"], trunkFlexion: snap.mcgill["flex"],
                rightSideBridge: snap.mcgill["right"], leftSideBridge: snap.mcgill["left"]))
            return Point(date: snap.date, weakLinks: count, asymmetry: mc.asymmetry.value)
        }
    }

    var body: some View {
        List {
            if points.isEmpty {
                ContentUnavailableView("No saved assessments",
                                       systemImage: "chart.line.uptrend.xyaxis",
                                       description: Text("Save an assessment to start tracking balance over time."))
            } else {
                Section("Weak links over time") {
                    Chart(points) { p in
                        BarMark(x: .value("Date", p.date, unit: .day),
                                y: .value("Weak links", p.weakLinks))
                        .foregroundStyle(Color.accentColor)
                    }
                    .frame(height: 200)
                }
                Section("Side-bridge asymmetry") {
                    Chart(points.filter { $0.asymmetry != nil }) { p in
                        LineMark(x: .value("Date", p.date, unit: .day),
                                 y: .value("Asymmetry %", (p.asymmetry ?? 0) * 100))
                        .foregroundStyle(SBTheme.gold)
                        PointMark(x: .value("Date", p.date, unit: .day),
                                  y: .value("Asymmetry %", (p.asymmetry ?? 0) * 100))
                        .foregroundStyle(SBTheme.gold)
                    }
                    .chartYAxisLabel("%")
                    .frame(height: 200)
                    RuleCaption()
                }
            }
        }
        .navigationTitle("Balance history")
    }
}

private struct RuleCaption: View {
    var body: some View {
        Text("Target asymmetry is under 5%. A persistent left/right gap is worth addressing before it shows up on the mat.")
            .font(.caption2).foregroundStyle(.secondary)
    }
}
