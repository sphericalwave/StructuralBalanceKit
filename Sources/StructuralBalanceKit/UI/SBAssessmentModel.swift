//
//  SBAssessmentModel.swift
//  StructuralBalanceKit
//
//  In-memory editing state for the assessment screen. Holds raw inputs and
//  derives every engine result on demand; commits/loads go through the store.
//

import SwiftUI
import Observation

@MainActor
@Observable
public final class SBAssessmentModel {
    // Reference lifts (lbs)
    public var bodyweight: Double?
    public var backSquat: Double?
    public var bench: Double?
    public var closeGrip: Double?

    // Per-lens inputs
    public var poliquinActuals: [String: Double] = [:]
    public var atgOwned: Set<String> = []
    public var qlLoad: Double?
    public var mcgill = McGillTimes()

    /// True once any field diverges from the last loaded/saved snapshot.
    public var isDirty = false

    public init() {}

    // MARK: - Derived

    public var lifts: ReferenceLifts {
        ReferenceLifts(bodyweight: bodyweight, backSquat: backSquat,
                       bench: bench, closeGripBench: closeGrip)
    }

    public var poliquinResults: [PoliquinResult] {
        BalanceEngine.evaluateAll(StandardsCatalog.poliquin, actuals: poliquinActuals, lifts: lifts)
    }

    public var weakLinks: [PoliquinResult] {
        BalanceEngine.weakLinks(poliquinResults)
    }

    public var mcgillResult: McGillResult {
        BalanceEngine.mcgill(mcgill)
    }

    public var qlResult: QLResult {
        BalanceEngine.qlExtension(load: qlLoad, bodyweight: bodyweight)
    }

    /// True once there's enough to render a meaningful screen.
    public var hasReference: Bool { backSquat != nil || bench != nil }

    // MARK: - Snapshot round-trip

    public func hydrate(from snap: AssessmentSnapshot) {
        bodyweight = snap.bodyweight
        backSquat = snap.backSquat
        bench = snap.bench
        closeGrip = snap.closeGrip
        poliquinActuals = snap.poliquinActuals
        atgOwned = Set(snap.atgOwned)
        qlLoad = snap.qlLoad
        mcgill = McGillTimes(
            backExtension: snap.mcgill["ext"],
            trunkFlexion: snap.mcgill["flex"],
            rightSideBridge: snap.mcgill["right"],
            leftSideBridge: snap.mcgill["left"])
        isDirty = false
    }

    public func snapshot() -> AssessmentSnapshot {
        AssessmentSnapshot(
            date: Date(),
            bodyweight: bodyweight, backSquat: backSquat, bench: bench, closeGrip: closeGrip,
            poliquinActuals: poliquinActuals,
            atgOwned: Array(atgOwned),
            qlLoad: qlLoad,
            mcgill: [
                "ext": mcgill.backExtension, "flex": mcgill.trunkFlexion,
                "right": mcgill.rightSideBridge, "left": mcgill.leftSideBridge,
            ].compactMapValues { $0 })
    }

    public func markDirty() { isDirty = true }
}
