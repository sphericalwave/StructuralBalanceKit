//
//  BalanceBar.swift
//  StructuralBalanceKit
//
//  The one bespoke visual: a ratio-space track with the target band centred,
//  a centre target tick, and a status-coloured marker + connector from centre.
//  Geometry comes straight from BalanceEngine (spec §6.2).
//

import SwiftUI

public struct BalanceBar: View {
    let result: PoliquinResult

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(result: PoliquinResult) { self.result = result }

    private var color: Color { SBTheme.color(result.status) }
    private let trackHeight: CGFloat = 10

    public var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let bandL = result.bandLeftPct / 100 * w
            let bandR = result.bandRightPct / 100 * w
            let center = 0.5 * w

            ZStack(alignment: .leading) {
                // Track
                Capsule()
                    .fill(Color.secondary.opacity(0.15))
                    .frame(height: trackHeight)

                // Balanced band
                Capsule()
                    .fill(Color.green.opacity(0.18))
                    .frame(width: max(bandR - bandL, 2), height: trackHeight)
                    .offset(x: bandL)

                // Centre target tick
                Rectangle()
                    .fill(Color.secondary.opacity(0.6))
                    .frame(width: 1.5, height: trackHeight + 6)
                    .offset(x: center - 0.75)

                if let pos = result.positionPct {
                    let x = pos / 100 * w
                    // Connector from centre to marker
                    Rectangle()
                        .fill(color.opacity(0.65))
                        .frame(width: abs(x - center), height: 3)
                        .offset(x: min(x, center))
                    // Marker
                    Circle()
                        .fill(color)
                        .frame(width: 14, height: 14)
                        .offset(x: x - 7)
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: pos)
                }
            }
            .frame(height: trackHeight + 6)
        }
        .frame(height: trackHeight + 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenSummary)
    }

    /// e.g. "Front squat, 12 percent under target, weak link."
    private var spokenSummary: String {
        let name = result.ratio.name
        switch result.status {
        case .empty:
            return "\(name), no data entered."
        case .balanced:
            return "\(name), balanced, within target."
        case .ahead:
            let pct = Int((result.deviation * 100).rounded())
            return "\(name), \(pct) percent above target."
        case .under, .severe:
            let pct = Int((result.deviation * 100).rounded())
            let tail = result.status == .severe ? ", weak link" : ""
            return "\(name), \(pct) percent under target\(tail)."
        }
    }
}

#if DEBUG
#Preview("BalanceBar") {
    BalanceBar(result: StructuralBalanceKitSamples.sampleResult)
        .frame(width: 320)
        .padding()
}
#endif
