//
//  ReferenceLifts.swift
//  StructuralBalanceKit
//
//  The handful of maxes every Poliquin ratio keys off. All loads are in the
//  app's canonical unit (pounds); the engine never converts — it works in
//  whatever unit these are supplied in, because every comparison is a ratio.
//

import Foundation

public enum RefLift: Equatable, Sendable {
    case squat, bench, closeGrip
}

public struct ReferenceLifts: Equatable, Sendable {
    public var bodyweight: Double?
    public var backSquat: Double?
    public var bench: Double?
    public var closeGripBench: Double?

    public init(
        bodyweight: Double? = nil,
        backSquat: Double? = nil,
        bench: Double? = nil,
        closeGripBench: Double? = nil
    ) {
        self.bodyweight = bodyweight
        self.backSquat = backSquat
        self.bench = bench
        self.closeGripBench = closeGripBench
    }

    /// Poliquin's upper reference. Falls back to 93% of bench when not entered.
    public var effectiveCloseGrip: Double? {
        closeGripBench ?? bench.map { $0 * 0.93 }
    }

    /// The load a given ratio compares against, or nil when unavailable.
    public func value(for ref: RefLift) -> Double? {
        switch ref {
        case .squat:     return backSquat
        case .bench:     return bench
        case .closeGrip: return effectiveCloseGrip
        }
    }
}
