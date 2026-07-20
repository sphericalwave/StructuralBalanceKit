//
//  PoliquinRatio.swift
//  StructuralBalanceKit
//
//  A Poliquin structural-balance entry scores one lift as a fraction range of
//  a reference lift. `RatioType` governs how the athlete's input maps to the
//  value that gets compared against the band.
//

import Foundation

public enum RatioType: Equatable, Sendable {
    /// Input is compared directly to ref × ratio.
    case load
    /// Compared value = bodyweight + input (weighted chin, dips).
    case bwload
    /// Input = per-hand DB weight for the rep target; compared directly.
    case repTest
}

public struct PoliquinRatio: Identifiable, Equatable, Sendable {
    public let id: String
    public let group: String
    public let name: String
    /// Optional cross-check hint shown under the name (e.g. OHP, chin).
    public let subLabel: String?
    public let ref: RefLift
    public let lo: Double
    public let hi: Double
    public let type: RatioType
    /// "spine" | "posterior" | "cuff" | "mobility", or nil.
    public let tag: String?
    /// true → 1.6× weight in weak-link ranking.
    public let priority: Bool

    public init(
        id: String,
        group: String,
        name: String,
        subLabel: String? = nil,
        ref: RefLift,
        lo: Double,
        hi: Double,
        type: RatioType,
        tag: String? = nil,
        priority: Bool = false
    ) {
        self.id = id
        self.group = group
        self.name = name
        self.subLabel = subLabel
        self.ref = ref
        self.lo = lo
        self.hi = hi
        self.type = type
        self.tag = tag
        self.priority = priority
    }
}

/// The scored outcome of one ratio against the athlete's input, including the
/// geometry the balance bar renders (all in ratio-space, band centred on 50%).
public struct PoliquinResult: Identifiable, Sendable {
    public let ratio: PoliquinRatio
    public let status: BalanceStatus
    /// The value compared against the band (input, bw+input, …). nil when empty.
    public let comparedValue: Double?
    public let expectedLo: Double?
    public let expectedMid: Double?
    public let expectedHi: Double?
    /// Fractional distance outside the band, for ranking. 0 when in band/empty.
    public let deviation: Double
    /// Marker position 3…97, or nil when there's nothing to plot.
    public let positionPct: Double?
    public let bandLeftPct: Double
    public let bandRightPct: Double

    public var id: String { ratio.id }

    /// Ranking score: deviation weighted by priority.
    public var weightedScore: Double {
        deviation * (ratio.priority ? 1.6 : 1.0)
    }
}
