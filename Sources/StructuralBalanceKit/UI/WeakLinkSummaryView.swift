//
//  WeakLinkSummaryView.swift
//  StructuralBalanceKit
//
//  Ranked weak links with horizontal magnitude bars. Appears once a reference
//  lift is present and at least one row scores under target.
//

import SwiftUI

struct WeakLinkSummaryView: View {
    let weakLinks: [PoliquinResult]

    var body: some View {
        if !weakLinks.isEmpty {
            Section("Weak links, ranked") {
                ForEach(weakLinks) { result in
                    WeakLinkRow(result: result, maxScore: weakLinks.first?.weightedScore ?? 1)
                }
            }
        }
    }
}

private struct WeakLinkRow: View {
    let result: PoliquinResult
    let maxScore: Double

    private var fraction: Double {
        guard maxScore > 0 else { return 0 }
        return min(result.weightedScore / maxScore, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(result.ratio.name).font(.subheadline)
                if let tag = result.ratio.tag {
                    TagChip(tag: tag, priority: result.ratio.priority)
                }
                Spacer()
                Text("\(Int((result.deviation * 100).rounded()))% under")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(SBTheme.color(result.status))
            }
            GeometryReader { geo in
                Capsule()
                    .fill(SBTheme.color(result.status))
                    .frame(width: max(geo.size.width * fraction, 4), height: 6)
            }
            .frame(height: 6)
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}
