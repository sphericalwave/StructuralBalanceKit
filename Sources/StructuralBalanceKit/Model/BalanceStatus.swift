//
//  BalanceStatus.swift
//  StructuralBalanceKit
//
//  Shared classification for all three lenses (Poliquin, ATG, McGill).
//

import Foundation

public enum BalanceStatus: Equatable, Sendable {
    /// Insufficient input to score.
    case empty
    /// Below the target band, but ≤15% under.
    case under
    /// More than 15% below the target band — a weak link.
    case severe
    /// Within the target band.
    case balanced
    /// Above the band. Informational, not a problem.
    case ahead

    /// A weak link is anything scored under target (mild or severe).
    public var isWeakLink: Bool { self == .under || self == .severe }
}
