//
//  McGillAssessment.swift
//  StructuralBalanceKit
//
//  Stuart McGill's core-endurance holds (seconds to failure) and the ratios
//  derived from them. The left/right side-bridge asymmetry is the metric most
//  worth watching for a grappler.
//

import Foundation

public struct McGillTimes: Equatable, Sendable {
    /// Biering-Sørensen back-extension hold.
    public var backExtension: Double?
    public var trunkFlexion: Double?
    public var rightSideBridge: Double?
    public var leftSideBridge: Double?

    public init(
        backExtension: Double? = nil,
        trunkFlexion: Double? = nil,
        rightSideBridge: Double? = nil,
        leftSideBridge: Double? = nil
    ) {
        self.backExtension = backExtension
        self.trunkFlexion = trunkFlexion
        self.rightSideBridge = rightSideBridge
        self.leftSideBridge = leftSideBridge
    }
}

/// One derived ratio: its value and whether it clears its target.
public struct McGillMetric: Equatable, Sendable {
    /// nil when inputs were insufficient (guards against divide-by-zero).
    public let value: Double?
    public let status: BalanceStatus

    public init(value: Double?, status: BalanceStatus) {
        self.value = value
        self.status = status
    }

    public static let empty = McGillMetric(value: nil, status: .empty)
}

public struct McGillResult: Equatable, Sendable {
    /// trunkFlexion / backExtension — target ≤ 1.0, flag if > 1.05.
    public let flexionExtension: McGillMetric
    /// mean side-bridge / backExtension — target < 0.75, flag if ≥ 0.75.
    public let sideBridgeExtension: McGillMetric
    /// |R − L| / max(R, L) — target < 0.05, flag (severe) if > 0.05.
    public let asymmetry: McGillMetric

    public init(
        flexionExtension: McGillMetric,
        sideBridgeExtension: McGillMetric,
        asymmetry: McGillMetric
    ) {
        self.flexionExtension = flexionExtension
        self.sideBridgeExtension = sideBridgeExtension
        self.asymmetry = asymmetry
    }
}
