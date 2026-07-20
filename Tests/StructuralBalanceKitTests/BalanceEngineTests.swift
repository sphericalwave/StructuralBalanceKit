//
//  BalanceEngineTests.swift
//  StructuralBalanceKitTests
//
//  Deterministic coverage of the compute layer (spec §10).
//

import XCTest
@testable import StructuralBalanceKit

final class BalanceEngineTests: XCTestCase {

    // A simple load ratio for boundary tests: squat 100 → band [80, 85].
    private let frontSquat = PoliquinRatio(
        id: "frontsq", group: "Squat family", name: "Front squat",
        ref: .squat, lo: 0.80, hi: 0.85, type: .load
    )
    private var lifts100: ReferenceLifts { ReferenceLifts(backSquat: 100) }

    // MARK: - Poliquin boundaries

    func testExactlyAtBandEdgesIsBalanced() {
        XCTAssertEqual(BalanceEngine.evaluate(frontSquat, input: 80, lifts: lifts100).status, .balanced)
        XCTAssertEqual(BalanceEngine.evaluate(frontSquat, input: 85, lifts: lifts100).status, .balanced)
    }

    func testJustBelowLowIsUnder() {
        // 79 vs lo 80: 1.25% under → under, not severe.
        let r = BalanceEngine.evaluate(frontSquat, input: 79, lifts: lifts100)
        XCTAssertEqual(r.status, .under)
        XCTAssertEqual(r.deviation, 0.0125, accuracy: 1e-9)
    }

    func testMoreThan15PercentBelowIsSevere() {
        // 60 vs lo 80: 25% under → severe.
        let r = BalanceEngine.evaluate(frontSquat, input: 60, lifts: lifts100)
        XCTAssertEqual(r.status, .severe)
        XCTAssertEqual(r.deviation, 0.25, accuracy: 1e-9)
    }

    func testAboveHighIsAhead() {
        let r = BalanceEngine.evaluate(frontSquat, input: 90, lifts: lifts100)
        XCTAssertEqual(r.status, .ahead)
    }

    func testMissingInputOrReferenceIsEmpty() {
        XCTAssertEqual(BalanceEngine.evaluate(frontSquat, input: nil, lifts: lifts100).status, .empty)
        XCTAssertEqual(BalanceEngine.evaluate(frontSquat, input: 80, lifts: ReferenceLifts()).status, .empty)
    }

    // MARK: - bwload (weighted chin)

    func testBwloadIncludesBodyweight() {
        // closeGrip 200 → band [190, 210]. bw 170 + 30 added = 200 → balanced.
        let chin = PoliquinRatio(id: "chin", group: "Upper body — pull", name: "Weighted chin-up",
                                 ref: .closeGrip, lo: 0.95, hi: 1.05, type: .bwload)
        let lifts = ReferenceLifts(bodyweight: 170, closeGripBench: 200)
        let r = BalanceEngine.evaluate(chin, input: 30, lifts: lifts)
        XCTAssertEqual(r.comparedValue, 200)
        XCTAssertEqual(r.status, .balanced)
    }

    func testBwloadWithoutBodyweightIsEmpty() {
        let chin = PoliquinRatio(id: "chin", group: "g", name: "chin",
                                 ref: .closeGrip, lo: 0.95, hi: 1.05, type: .bwload)
        let r = BalanceEngine.evaluate(chin, input: 30, lifts: ReferenceLifts(closeGripBench: 200))
        XCTAssertEqual(r.status, .empty)
    }

    // MARK: - repTest (external rotation)

    func testRepTestComparesInputDirectly() {
        // closeGrip 200 → band [19, 21]. per-hand 20 → balanced, no bodyweight added.
        let exrot = PoliquinRatio(id: "exrot", group: "Shoulder health", name: "External rotation",
                                  ref: .closeGrip, lo: 0.095, hi: 0.105, type: .repTest,
                                  tag: "cuff", priority: true)
        let lifts = ReferenceLifts(bodyweight: 180, closeGripBench: 200)
        let r = BalanceEngine.evaluate(exrot, input: 20, lifts: lifts)
        XCTAssertEqual(r.comparedValue, 20)
        XCTAssertEqual(r.status, .balanced)
    }

    // MARK: - Close-grip fallback

    func testCloseGripFallsBackTo93PercentOfBench() {
        let lifts = ReferenceLifts(bench: 100)
        XCTAssertEqual(lifts.effectiveCloseGrip, 93)
    }

    func testDependentRowComputesOffFallback() {
        // No close-grip entered; bench 100 → effective 93. exrot band [8.835, 9.765].
        let exrot = PoliquinRatio(id: "exrot", group: "g", name: "ext rot",
                                  ref: .closeGrip, lo: 0.095, hi: 0.105, type: .repTest)
        let r = BalanceEngine.evaluate(exrot, input: 9, lifts: ReferenceLifts(bench: 100))
        XCTAssertNotEqual(r.status, .empty)
        XCTAssertEqual(r.status, .balanced)
    }

    // MARK: - Weak-link ranking

    func testPriorityOutranksEqualDeviation() {
        let base = ReferenceLifts(backSquat: 100)
        let prio = PoliquinRatio(id: "p", group: "g", name: "prio",
                                 ref: .squat, lo: 0.80, hi: 0.85, type: .load, priority: true)
        let plain = PoliquinRatio(id: "n", group: "g", name: "plain",
                                  ref: .squat, lo: 0.80, hi: 0.85, type: .load, priority: false)
        // Same input → same raw deviation; priority weight (1.6×) breaks the tie.
        let results = [
            BalanceEngine.evaluate(plain, input: 60, lifts: base),
            BalanceEngine.evaluate(prio, input: 60, lifts: base),
        ]
        let ranked = BalanceEngine.weakLinks(results)
        XCTAssertEqual(ranked.first?.ratio.id, "p")
    }

    func testWeakLinkListCappedAtSix() {
        let base = ReferenceLifts(backSquat: 100)
        let results = (0..<7).map { i in
            BalanceEngine.evaluate(
                PoliquinRatio(id: "r\(i)", group: "g", name: "n\(i)",
                              ref: .squat, lo: 0.80, hi: 0.85, type: .load),
                input: 50, lifts: base)   // all severe
        }
        XCTAssertEqual(BalanceEngine.weakLinks(results).count, 6)
    }

    // MARK: - ATG targets

    func testPerHandTargetIsQuarterBodyweight() {
        let split = StandardsCatalog.atg.first { $0.id == "split" }!
        let t = BalanceEngine.atgTarget(split, bodyweight: 200)
        XCTAssertEqual(t.load, 50)
        XCTAssertFalse(t.bodyweightMissing)
    }

    func testCapabilityOnlyHasNoLoad() {
        let patrick = StandardsCatalog.atg.first { $0.id == "patrick" }!
        let t = BalanceEngine.atgTarget(patrick, bodyweight: 200)
        XCTAssertNil(t.load)
        XCTAssertEqual(t.text, "25 reps")
    }

    func testMissingBodyweightDegradesToPercentString() {
        let atgsq = StandardsCatalog.atg.first { $0.id == "atgsq" }!
        let t = BalanceEngine.atgTarget(atgsq, bodyweight: nil)
        XCTAssertNil(t.load)
        XCTAssertTrue(t.bodyweightMissing)
        XCTAssertTrue(t.text.contains("% BW"), "got \(t.text)")
    }

    func testHoldStandardShowsSeconds() {
        let lsit = StandardsCatalog.atg.first { $0.id == "lsit" }!
        XCTAssertEqual(BalanceEngine.atgTarget(lsit, bodyweight: 200).text, "hold 15s")
    }

    // MARK: - QL extension

    func testQLMetWhenLoadReachesQuarterBodyweight() {
        let r = BalanceEngine.qlExtension(load: 50, bodyweight: 200)
        XCTAssertTrue(r.met)
        XCTAssertEqual(r.targetLoad, 50)
        XCTAssertEqual(r.status, .balanced)
    }

    func testQLGapWhenBelowTarget() {
        let r = BalanceEngine.qlExtension(load: 40, bodyweight: 200)
        XCTAssertFalse(r.met)
        XCTAssertEqual(r.gapPct!, -0.2, accuracy: 1e-9)
        XCTAssertEqual(r.status, .severe)
    }

    func testQLEmptyWhenInputsMissing() {
        XCTAssertEqual(BalanceEngine.qlExtension(load: nil, bodyweight: 200).status, .empty)
        XCTAssertEqual(BalanceEngine.qlExtension(load: 40, bodyweight: nil).status, .empty)
    }

    // MARK: - McGill

    func testMcGillRatios() {
        let r = BalanceEngine.mcgill(McGillTimes(
            backExtension: 100, trunkFlexion: 90,
            rightSideBridge: 70, leftSideBridge: 70))
        XCTAssertEqual(r.flexionExtension.value!, 0.9, accuracy: 1e-9)
        XCTAssertEqual(r.flexionExtension.status, .balanced)
        XCTAssertEqual(r.sideBridgeExtension.value!, 0.7, accuracy: 1e-9)
        XCTAssertEqual(r.sideBridgeExtension.status, .balanced)
        XCTAssertEqual(r.asymmetry.value!, 0, accuracy: 1e-9)
        XCTAssertEqual(r.asymmetry.status, .balanced)
    }

    func testMcGillFlagsExcessFlexionAndAsymmetry() {
        let r = BalanceEngine.mcgill(McGillTimes(
            backExtension: 100, trunkFlexion: 110,
            rightSideBridge: 100, leftSideBridge: 80))
        XCTAssertEqual(r.flexionExtension.status, .severe)   // 1.1 > 1.05
        XCTAssertEqual(r.sideBridgeExtension.status, .severe) // 0.9 ≥ 0.75
        XCTAssertEqual(r.asymmetry.value!, 0.2, accuracy: 1e-9)
        XCTAssertEqual(r.asymmetry.status, .severe)          // 0.2 > 0.05
    }

    func testMcGillZeroDenominatorsAreEmptyNotNaN() {
        let zeroExt = BalanceEngine.mcgill(McGillTimes(
            backExtension: 0, trunkFlexion: 90,
            rightSideBridge: 0, leftSideBridge: 0))
        XCTAssertEqual(zeroExt.flexionExtension.status, .empty)
        XCTAssertNil(zeroExt.flexionExtension.value)
        XCTAssertEqual(zeroExt.sideBridgeExtension.status, .empty)
        XCTAssertEqual(zeroExt.asymmetry.status, .empty)
    }

    // MARK: - Unit-agnostic invariant (we store lbs; no conversion layer)

    func testClassificationIsUnitAgnostic() {
        // Scaling every load by a constant (as a unit change would) must not
        // change the classification, since every comparison is a ratio.
        let k = 2.2046226218
        let lb = ReferenceLifts(backSquat: 100)
        let kgLike = ReferenceLifts(backSquat: 100 * k)
        XCTAssertEqual(
            BalanceEngine.evaluate(frontSquat, input: 79, lifts: lb).status,
            BalanceEngine.evaluate(frontSquat, input: 79 * k, lifts: kgLike).status
        )
    }

    // MARK: - Catalog integrity

    func testCatalogIdsAreUnique() {
        XCTAssertEqual(Set(StandardsCatalog.poliquin.map(\.id)).count, StandardsCatalog.poliquin.count)
        XCTAssertEqual(Set(StandardsCatalog.atg.map(\.id)).count, StandardsCatalog.atg.count)
    }
}
