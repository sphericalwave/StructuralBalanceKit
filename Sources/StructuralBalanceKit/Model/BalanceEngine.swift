//
//  BalanceEngine.swift
//  StructuralBalanceKit
//
//  The deterministic compute layer. Pure functions only — no SwiftUI, no
//  HealthKit, no Date.now. Ported directly from the validated artifact.
//

import Foundation

public enum BalanceEngine {

    // Severe threshold: more than 15% below the bottom of the band.
    private static let severeThreshold = 0.15
    // Poliquin's fallback: close-grip ≈ 93% of bench (see ReferenceLifts).

    private static func clamp(_ x: Double, _ lo: Double, _ hi: Double) -> Double {
        min(max(x, lo), hi)
    }

    // MARK: - Poliquin

    /// Score one ratio against the athlete's entered value.
    public static func evaluate(
        _ ratio: PoliquinRatio,
        input: Double?,
        lifts: ReferenceLifts
    ) -> PoliquinResult {
        let ref = lifts.value(for: ratio.ref)

        // Band geometry is independent of input, so compute it first.
        let bandMid = (ratio.lo + ratio.hi) / 2
        let bandLeft = clamp(50 + (ratio.lo / bandMid - 1) * 100, 2, 98)
        let bandRight = clamp(50 + (ratio.hi / bandMid - 1) * 100, 2, 98)

        // The value we actually compare against the band.
        let compared: Double?
        switch ratio.type {
        case .load, .repTest:
            compared = input
        case .bwload:
            if let input, let bw = lifts.bodyweight {
                compared = bw + input
            } else {
                compared = nil
            }
        }

        guard let ref, let compared else {
            return PoliquinResult(
                ratio: ratio, status: .empty, comparedValue: nil,
                expectedLo: ref.map { $0 * ratio.lo },
                expectedMid: ref.map { $0 * bandMid },
                expectedHi: ref.map { $0 * ratio.hi },
                deviation: 0, positionPct: nil,
                bandLeftPct: bandLeft, bandRightPct: bandRight
            )
        }

        let expectedLo = ref * ratio.lo
        let expectedHi = ref * ratio.hi
        let expectedMid = ref * bandMid

        let status: BalanceStatus
        let deviation: Double
        if compared < expectedLo {
            let severity = (expectedLo - compared) / expectedLo
            status = severity > severeThreshold ? .severe : .under
            deviation = severity
        } else if compared > expectedHi {
            status = .ahead
            deviation = (compared - expectedHi) / expectedHi
        } else {
            status = .balanced
            deviation = 0
        }

        let position = clamp(50 + (compared / expectedMid - 1) * 100, 3, 97)

        return PoliquinResult(
            ratio: ratio, status: status, comparedValue: compared,
            expectedLo: expectedLo, expectedMid: expectedMid, expectedHi: expectedHi,
            deviation: deviation, positionPct: position,
            bandLeftPct: bandLeft, bandRightPct: bandRight
        )
    }

    /// Score the whole Poliquin catalog. `actuals` maps ratio.id → entered value.
    public static func evaluateAll(
        _ ratios: [PoliquinRatio],
        actuals: [String: Double],
        lifts: ReferenceLifts
    ) -> [PoliquinResult] {
        ratios.map { evaluate($0, input: actuals[$0.id], lifts: lifts) }
    }

    /// Ranked weak links: under/severe only, priority-weighted, capped at 6.
    public static func weakLinks(_ results: [PoliquinResult]) -> [PoliquinResult] {
        results
            .filter { $0.status.isWeakLink }
            .sorted { $0.weightedScore > $1.weightedScore }
            .prefix(6)
            .map { $0 }
    }

    // MARK: - ATG

    /// Compute an ATG standard's target load + display string.
    public static func atgTarget(
        _ std: ATGStandard,
        bodyweight: Double?,
        unit: String = "lb"
    ) -> ATGTarget {
        // Capability-only rows carry no load.
        guard let pct = std.pctBodyweight else {
            if let hold = std.holdSeconds {
                return ATGTarget(load: nil, text: "hold \(hold)s", bodyweightMissing: false)
            }
            let reps = std.repTarget.isEmpty ? "for reps" : "\(std.repTarget) reps"
            return ATGTarget(load: nil, text: reps, bodyweightMissing: false)
        }

        let siteWord: String
        switch std.site {
        case .perHand: siteWord = " per hand"
        case .onBack:  siteWord = " on back"
        case .total, .none: siteWord = ""
        }
        let repsSuffix = std.repTarget.isEmpty ? "" : " × \(std.repTarget)"

        guard let bw = bodyweight, bw > 0 else {
            let pctText = pct * 100
            let pctStr = pctText == pctText.rounded() ? String(Int(pctText)) : String(format: "%.1f", pctText)
            return ATGTarget(
                load: nil,
                text: "\(pctStr)% BW\(siteWord)\(repsSuffix)",
                bodyweightMissing: true
            )
        }

        let load = bw * pct
        return ATGTarget(
            load: load,
            text: "\(Int(load.rounded())) \(unit)\(siteWord)\(repsSuffix)",
            bodyweightMissing: false
        )
    }

    /// The ATG QL extension: met when load ≥ 0.25 × bodyweight.
    public static func qlExtension(load: Double?, bodyweight: Double?) -> QLResult {
        guard let bw = bodyweight, bw > 0 else {
            return QLResult(targetLoad: nil, met: false, gapPct: nil, status: .empty)
        }
        let target = bw * 0.25
        guard let load else {
            return QLResult(targetLoad: target, met: false, gapPct: nil, status: .empty)
        }
        if load >= target {
            return QLResult(targetLoad: target, met: true, gapPct: nil, status: .balanced)
        }
        let gap = (load - target) / target   // negative
        return QLResult(targetLoad: target, met: false, gapPct: gap, status: .severe)
    }

    // MARK: - McGill

    public static func mcgill(_ t: McGillTimes) -> McGillResult {
        McGillResult(
            flexionExtension: flexionExtension(t),
            sideBridgeExtension: sideBridgeExtension(t),
            asymmetry: asymmetry(t)
        )
    }

    private static func flexionExtension(_ t: McGillTimes) -> McGillMetric {
        guard let ext = t.backExtension, ext > 0, let flex = t.trunkFlexion else {
            return .empty
        }
        let v = flex / ext
        return McGillMetric(value: v, status: v > 1.05 ? .severe : .balanced)
    }

    private static func sideBridgeExtension(_ t: McGillTimes) -> McGillMetric {
        guard let ext = t.backExtension, ext > 0,
              let r = t.rightSideBridge, let l = t.leftSideBridge else {
            return .empty
        }
        let v = ((r + l) / 2) / ext
        return McGillMetric(value: v, status: v >= 0.75 ? .severe : .balanced)
    }

    private static func asymmetry(_ t: McGillTimes) -> McGillMetric {
        guard let r = t.rightSideBridge, let l = t.leftSideBridge else { return .empty }
        let denom = max(r, l)
        guard denom > 0 else { return .empty }
        let v = abs(r - l) / denom
        return McGillMetric(value: v, status: v > 0.05 ? .severe : .balanced)
    }
}
