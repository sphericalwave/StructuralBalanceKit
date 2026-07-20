//
//  StandardsCatalog.swift
//  StructuralBalanceKit
//
//  The embedded reference tables. Single source of truth for both the
//  diagnostic engine and the GPP Skill seeding (see GppSeed metadata).
//  Numbers are restated verbatim from the validated artifact.
//

import Foundation

public enum StandardsCatalog {

    // MARK: - Poliquin ratios

    public static let poliquin: [PoliquinRatio] = [
        // Squat family
        .init(id: "frontsq", group: "Squat family", name: "Front squat",
              ref: .squat, lo: 0.80, hi: 0.85, type: .load),
        .init(id: "highbar", group: "Squat family", name: "High-bar back squat",
              ref: .squat, lo: 0.90, hi: 0.95, type: .load),
        .init(id: "ohsquat", group: "Squat family", name: "Overhead squat",
              ref: .squat, lo: 0.60, hi: 0.65, type: .load, tag: "mobility"),
        .init(id: "powclean", group: "Squat family", name: "Power clean",
              ref: .squat, lo: 0.62, hi: 0.66, type: .load),

        // Posterior chain & spine
        .init(id: "deadlift", group: "Posterior chain & spine", name: "Deadlift",
              ref: .squat, lo: 1.20, hi: 1.40, type: .load, tag: "posterior", priority: true),
        .init(id: "rdl", group: "Posterior chain & spine", name: "Romanian deadlift",
              ref: .squat, lo: 0.85, hi: 1.00, type: .load, tag: "posterior", priority: true),
        .init(id: "goodm", group: "Posterior chain & spine", name: "Good morning",
              ref: .squat, lo: 0.70, hi: 0.75, type: .load, tag: "spine", priority: true),

        // Upper body — push
        .init(id: "cgbench", group: "Upper body — push", name: "Close-grip bench",
              ref: .bench, lo: 0.90, hi: 0.95, type: .load),
        .init(id: "incline", group: "Upper body — push", name: "Incline barbell press",
              ref: .bench, lo: 0.80, hi: 0.87, type: .load),
        .init(id: "ohp", group: "Upper body — push", name: "Overhead press",
              subLabel: "cross-check ≈ 50% of squat (ATG)",
              ref: .bench, lo: 0.60, hi: 0.66, type: .load),
        .init(id: "btn", group: "Upper body — push", name: "Behind-neck press",
              ref: .bench, lo: 0.55, hi: 0.60, type: .load, tag: "mobility"),

        // Upper body — pull
        .init(id: "chin", group: "Upper body — pull", name: "Weighted chin-up",
              subLabel: "target ≈ your close-grip bench",
              ref: .closeGrip, lo: 0.95, hi: 1.05, type: .bwload),
        .init(id: "row", group: "Upper body — pull", name: "Barbell row (Pendlay)",
              ref: .bench, lo: 0.70, hi: 0.75, type: .load),

        // Shoulder health
        .init(id: "exrot", group: "Shoulder health", name: "External rotation ×8 (per hand)",
              ref: .closeGrip, lo: 0.095, hi: 0.105, type: .repTest, tag: "cuff", priority: true),
    ]

    /// The five Poliquin groups, in display order.
    public static let poliquinGroups: [String] = [
        "Squat family",
        "Posterior chain & spine",
        "Upper body — push",
        "Upper body — pull",
        "Shoulder health",
    ]

    // MARK: - ATG standards

    public static let atg: [ATGStandard] = [
        // Lower body & posterior chain
        .init(id: "split", section: .lower, name: "ATG split squat",
              pctBodyweight: 0.25, site: .perHand, repTarget: "for reps",
              detail: "flat ground, hamstring to calf"),
        .init(id: "atgsq", section: .lower, name: "ATG squat",
              pctBodyweight: 0.25, site: .total, repTarget: "20",
              detail: "heels-elevated goblet"),
        .init(id: "seatgm", section: .lower, name: "Seated good morning",
              pctBodyweight: 0.50, site: .onBack, repTarget: "",
              detail: "abs to bench, thighs parallel, no rounding"),
        .init(id: "rdlbb", section: .lower, name: "ATG RDL (barbell)",
              pctBodyweight: 1.00, site: .onBack, repTarget: "10",
              detail: "back parallel, no rounding"),
        .init(id: "rdldb", section: .lower, name: "ATG RDL (dumbbell)",
              pctBodyweight: 0.25, site: .perHand, repTarget: "20",
              detail: "per hand"),
        .init(id: "poli", section: .lower, name: "Poliquin step-up",
              pctBodyweight: 0.66, site: .onBack, repTarget: "20",
              detail: "3–4in box, heels elevated ≥45°"),
        .init(id: "jeff", section: .lower, name: "Jefferson curl",
              pctBodyweight: 0.25, site: .total, repTarget: "10",
              detail: "wrists below toes"),
        .init(id: "tibbar", section: .lower, name: "Tibialis raise (tib bar)",
              pctBodyweight: 0.25, site: .total, repTarget: "5×5",
              detail: ""),
        .init(id: "slcalf", section: .lower, name: "Single-leg calf raise",
              pctBodyweight: 0.25, site: .total, repTarget: "10",
              detail: "dumbbell"),
        .init(id: "backext", section: .lower, name: "Back extension (single-leg)",
              pctBodyweight: 1.00, site: .onBack, repTarget: "",
              detail: "2s hold at top, no bounce", tag: "spine", priority: true),
        .init(id: "revsq", section: .lower, name: "Reverse squat (cable pull-in)",
              pctBodyweight: 0.50, site: .total, repTarget: "20",
              detail: ""),
        .init(id: "sled", section: .lower, name: "Reverse sled pull",
              pctBodyweight: 0.50, site: .total, repTarget: "",
              detail: "~40m, maximize burn"),
        .init(id: "monkey", section: .lower, name: "MonkeyFeet knee raise",
              pctBodyweight: 0.10, site: .total, repTarget: "20",
              detail: ""),
        .init(id: "patrick", section: .lower, name: "Patrick step",
              pctBodyweight: nil, site: .none, repTarget: "25",
              detail: "consecutive, full ankle bend"),
        .init(id: "standtib", section: .lower, name: "Standing tibialis raise",
              pctBodyweight: nil, site: .none, repTarget: "25",
              detail: "2s pause top + bottom"),
        .init(id: "sissy", section: .lower, name: "Sissy squat",
              pctBodyweight: nil, site: .none, repTarget: "20",
              detail: "shins parallel to floor"),
        .init(id: "nordic", section: .lower, name: "Nordic curl",
              pctBodyweight: nil, site: .none, repTarget: "10",
              detail: "4s eccentric, 1s pause bottom"),
        .init(id: "hlr", section: .lower, name: "Hanging leg raise",
              pctBodyweight: nil, site: .none, repTarget: "10",
              detail: "toes to bar, 2s eccentric"),
        .init(id: "garh", section: .lower, name: "Garhammer raise",
              pctBodyweight: nil, site: .none, repTarget: "10",
              detail: "level 2"),
        .init(id: "lsit", section: .lower, name: "L-sit",
              pctBodyweight: nil, site: .none, repTarget: "", holdSeconds: 15,
              detail: "flat ground"),

        // Upper body
        .init(id: "incdb", section: .upper, name: "45° incline DB press",
              pctBodyweight: 0.33, site: .perHand, repTarget: "10",
              detail: "66% BW total"),
        .init(id: "facep", section: .upper, name: "Face pull",
              pctBodyweight: 0.33, site: .total, repTarget: "10",
              detail: ""),
        .init(id: "trap3", section: .upper, name: "Trap-3 raise",
              pctBodyweight: 0.10, site: .perHand, repTarget: "hold",
              detail: "arms extended at 45°", tag: "cuff", priority: true),
        .init(id: "atgsp", section: .upper, name: "ATG shoulder press",
              pctBodyweight: 0.25, site: .perHand, repTarget: "10",
              detail: "50% BW total"),
        .init(id: "pullov", section: .upper, name: "Cross-bench pullover",
              pctBodyweight: 0.25, site: .total, repTarget: "10",
              detail: ""),
        .init(id: "atgexrot", section: .upper, name: "External rotation",
              pctBodyweight: 0.10, site: .perHand, repTarget: "10",
              detail: "5% BW = excellent for most", tag: "cuff", priority: true),
        .init(id: "atgdip", section: .upper, name: "ATG dip",
              pctBodyweight: nil, site: .none, repTarget: "12",
              detail: "full ROM"),
        .init(id: "atgchin", section: .upper, name: "ATG chin-up",
              pctBodyweight: nil, site: .none, repTarget: "10",
              detail: "dead hang, shoulders to bar"),
    ]

    // MARK: - Footnote (liability boundary — keep verbatim)

    public static let footnote = """
    A flashlight, not a verdict. This screen points at where your chain is \
    likely under-built relative to well-sourced strength standards — it is not \
    a diagnosis or a coaching prescription.

    Provenance: ATG figures are Ben Patrick's Standards program as publicly \
    compiled; versions vary and evolve. Split squat and RDL are confirmed in \
    his own writing. Poliquin ratios are structural-balance targets from the \
    Poliquin/strength-coaching literature. Treat all as well-sourced targets, \
    not fixed law.

    Not medical advice. Nothing here diagnoses, treats, or prevents any \
    condition. Consult a qualified professional before acting on it.
    """
}
