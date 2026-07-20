//
//  ATGStandard.swift
//  StructuralBalanceKit
//
//  Ben Patrick (ATG) capability standards. Unlike Poliquin ratios these key
//  off bodyweight only — a percent-of-bodyweight load at a fixed rep count,
//  or a pure bodyweight capability (reps / hold).
//

import Foundation

public enum ATGSection: Equatable, Sendable {
    case lower, upper
}

public enum ATGLoadSite: Equatable, Sendable {
    case perHand, onBack, total
    /// Bodyweight-only capability — no external load.
    case none
}

public struct ATGStandard: Identifiable, Equatable, Sendable {
    public let id: String
    public let section: ATGSection
    public let name: String
    /// Fraction of bodyweight. nil = bodyweight-only capability.
    public let pctBodyweight: Double?
    public let site: ATGLoadSite
    /// "10", "5×5", "for reps", "" etc.
    public let repTarget: String
    /// Seconds, for held standards (L-sit).
    public let holdSeconds: Int?
    public let detail: String
    /// "spine" | "cuff", or nil.
    public let tag: String?
    public let priority: Bool

    public init(
        id: String,
        section: ATGSection,
        name: String,
        pctBodyweight: Double?,
        site: ATGLoadSite,
        repTarget: String,
        holdSeconds: Int? = nil,
        detail: String,
        tag: String? = nil,
        priority: Bool = false
    ) {
        self.id = id
        self.section = section
        self.name = name
        self.pctBodyweight = pctBodyweight
        self.site = site
        self.repTarget = repTarget
        self.holdSeconds = holdSeconds
        self.detail = detail
        self.tag = tag
        self.priority = priority
    }
}

/// A computed ATG target: the load (if any) plus the display string.
public struct ATGTarget: Equatable, Sendable {
    /// Target load in the display unit, or nil for capability-only rows.
    public let load: Double?
    /// Rendered target, e.g. "45 lb per hand × 10" or "25 reps".
    public let text: String
    /// True when bodyweight was needed but not supplied (text falls back to %BW).
    public let bodyweightMissing: Bool

    public init(load: Double?, text: String, bodyweightMissing: Bool) {
        self.load = load
        self.text = text
        self.bodyweightMissing = bodyweightMissing
    }
}

/// The ATG QL extension standard: 0.25 × bodyweight × 10 explosive reps.
public struct QLResult: Equatable, Sendable {
    /// Target load (bodyweight × 0.25), or nil when bodyweight is missing.
    public let targetLoad: Double?
    public let met: Bool
    /// Negative fractional gap vs target when below it; nil when met or empty.
    public let gapPct: Double?
    public let status: BalanceStatus

    public init(targetLoad: Double?, met: Bool, gapPct: Double?, status: BalanceStatus) {
        self.targetLoad = targetLoad
        self.met = met
        self.gapPct = gapPct
        self.status = status
    }
}
