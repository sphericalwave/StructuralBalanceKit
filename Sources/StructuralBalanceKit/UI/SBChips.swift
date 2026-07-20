//
//  SBChips.swift
//  StructuralBalanceKit
//
//  Capsule chips, mirroring GPP's CompletionChip idiom (tinted fill + solid
//  text).
//

import SwiftUI

struct StatusChip: View {
    let status: BalanceStatus
    var body: some View {
        if status != .empty {
            Text(status.label)
                .font(.caption2.weight(.semibold))
                .padding(.horizontal, 8).padding(.vertical, 3)
                .background(SBTheme.color(status).opacity(0.18), in: Capsule())
                .foregroundStyle(SBTheme.color(status))
        }
    }
}

struct TagChip: View {
    let tag: String
    let priority: Bool
    var body: some View {
        Text(tag.sbTagLabel)
            .font(.caption2.weight(.medium))
            .padding(.horizontal, 7).padding(.vertical, 2)
            .background((priority ? SBTheme.priority : Color.secondary).opacity(0.15), in: Capsule())
            .foregroundStyle(priority ? SBTheme.priority : Color.secondary)
    }
}
