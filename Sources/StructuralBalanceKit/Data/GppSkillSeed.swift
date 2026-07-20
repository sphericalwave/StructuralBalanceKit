//
//  GppSkillSeed.swift
//  StructuralBalanceKit
//
//  Maps the standards catalog onto the fields GPP's Skill model needs, so the
//  host app can seed these as real trainable exercises without duplicating any
//  numbers. ATG rows carry %-of-bodyweight load targets (a direct fit for
//  Skill.standardPct); Poliquin lifts are created as exercises only — their
//  target is lift-to-lift and lives in the diagnostic, not as a %BW score.
//

import Foundation

public struct GppSkillSeed: Equatable, Sendable {
    public let name: String
    public let family: String
    /// Load target as a percent of bodyweight (0 = no %BW target).
    public let standardPct: Double
    /// Reps the target load must be lifted for (0 = load-only / capability).
    public let targetReps: Int
    /// True where the athlete hoists their own bodyweight (chin/dip).
    public let bodyweightLoaded: Bool
    public let instructions: String

    public init(name: String, family: String, standardPct: Double,
                targetReps: Int, bodyweightLoaded: Bool, instructions: String) {
        self.name = name
        self.family = family
        self.standardPct = standardPct
        self.targetReps = targetReps
        self.bodyweightLoaded = bodyweightLoaded
        self.instructions = instructions
    }
}

public extension StandardsCatalog {
    static let atgLowerFamily = "ATG Standards — Lower"
    static let atgUpperFamily = "ATG Standards — Upper"
    static let poliquinFamily = "Poliquin Balance"

    /// New families the seeds introduce, with a stable display order after the
    /// existing GPP catalog.
    static let gppSeedFamilies: [(name: String, order: Int)] = [
        (atgLowerFamily, 100), (atgUpperFamily, 101), (poliquinFamily, 102),
    ]

    private static let bodyweightLoadedIDs: Set<String> = ["atgdip", "atgchin", "chin"]

    static var gppSkillSeeds: [GppSkillSeed] {
        let atgSeeds = atg.map { std -> GppSkillSeed in
            GppSkillSeed(
                name: std.name,
                family: std.section == .lower ? atgLowerFamily : atgUpperFamily,
                standardPct: (std.pctBodyweight ?? 0) * 100,
                targetReps: Int(std.repTarget) ?? 0,      // "5×5"/"for reps"/"hold"/"" → 0
                bodyweightLoaded: bodyweightLoadedIDs.contains(std.id),
                instructions: std.detail)
        }
        let poliquinSeeds = poliquin.map { ratio -> GppSkillSeed in
            GppSkillSeed(
                name: ratio.name,
                family: poliquinFamily,
                standardPct: 0,       // relative-to-lift target, not %BW
                targetReps: 0,
                bodyweightLoaded: bodyweightLoadedIDs.contains(ratio.id),
                instructions: ratio.subLabel ?? "")
        }
        return atgSeeds + poliquinSeeds
    }
}
