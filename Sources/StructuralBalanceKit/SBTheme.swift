//
//  SBTheme.swift
//  StructuralBalanceKit
//
//  Semantic colours + short labels for the balance lenses. No design-token
//  module is linked in the host, so these follow GPP's own idiom: computed
//  colours off system literals (cf. ProgressionDecision.color), brand accent
//  for priority, and a gold for the QL highlight.
//

import SwiftUI

public enum SBTheme {
    public static func color(_ status: BalanceStatus) -> Color {
        switch status {
        case .balanced: return .green
        case .under:    return .orange
        case .severe:   return .red
        case .ahead:    return .blue
        case .empty:    return .secondary
        }
    }

    /// Brand accent, used for priority tag chips.
    public static let priority = Color.accentColor
    /// Gold highlight for the QL extension row.
    public static let gold = Color(red: 0.80, green: 0.62, blue: 0.15)
}

public extension BalanceStatus {
    /// Short chip label.
    var label: String {
        switch self {
        case .balanced: return "Balanced"
        case .under:    return "Under"
        case .severe:   return "Weak link"
        case .ahead:    return "Ahead"
        case .empty:    return ""
        }
    }
}

extension String {
    /// Human phrase for a Poliquin tag chip.
    var sbTagLabel: String {
        switch self {
        case "spine":     return "Spine"
        case "posterior": return "Posterior"
        case "cuff":      return "Cuff"
        case "mobility":  return "Mobility"
        default:          return capitalized
        }
    }
}
