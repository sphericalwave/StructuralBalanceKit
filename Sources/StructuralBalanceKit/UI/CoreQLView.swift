//
//  CoreQLView.swift
//  StructuralBalanceKit
//
//  McGill core-endurance holds → three derived metric cards, plus the
//  gold-accented ATG QL extension row with its own load input.
//

import SwiftUI

struct CoreQLView: View {
    @Bindable var model: SBAssessmentModel

    private var mc: McGillResult { model.mcgillResult }

    var body: some View {
        Section("Core & QL endurance") {
            timeRow("Back extension (Biering-Sørensen)", $model.mcgill.backExtension)
            timeRow("Trunk flexion", $model.mcgill.trunkFlexion)
            timeRow("Right side bridge", $model.mcgill.rightSideBridge)
            timeRow("Left side bridge", $model.mcgill.leftSideBridge)

            VStack(spacing: 8) {
                MetricCard(title: "Flexion / extension", target: "target ≤ 1.0",
                           metric: mc.flexionExtension)
                MetricCard(title: "Side bridge / extension", target: "target < 0.75",
                           metric: mc.sideBridgeExtension)
                MetricCard(title: "L / R asymmetry", target: "target < 5%",
                           metric: mc.asymmetry, asPercent: true)
            }
            .padding(.vertical, 2)

            QLExtensionRow(model: model)
        }
    }

    private func timeRow(_ label: String, _ binding: Binding<Double?>) -> some View {
        LabeledContent(label) {
            SBNumberField(placeholder: "0", value: binding, suffix: "s") { model.markDirty() }
        }
    }
}

private struct MetricCard: View {
    let title: String
    let target: String
    let metric: McGillMetric
    var asPercent = false

    private var valueText: String {
        guard let v = metric.value else { return "—" }
        return asPercent ? "\(Int((v * 100).rounded()))%" : String(format: "%.2f", v)
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.caption.weight(.medium))
                Text(target).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
            Text(valueText)
                .font(.title3.weight(.semibold).monospacedDigit())
                .foregroundStyle(SBTheme.color(metric.status))
        }
        .padding(10)
        .background(SBTheme.color(metric.status).opacity(0.10), in: RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(valueText), \(metric.status.label)")
    }
}

private struct QLExtensionRow: View {
    @Bindable var model: SBAssessmentModel

    private var ql: QLResult { model.qlResult }

    private var statusText: String {
        if ql.status == .empty { return "enter load" }
        if ql.met { return "met" }
        if let gap = ql.gapPct { return "\(Int((gap * 100).rounded()))%" }
        return ""
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("QL extension").font(.subheadline.weight(.medium))
                Text("0.25 × BW × 10").font(.caption2).foregroundStyle(.secondary)
                Spacer()
                Text(statusText)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(ql.met ? .green : (ql.status == .empty ? .secondary : .red))
            }
            HStack {
                SBNumberField(placeholder: "0", value: $model.qlLoad, suffix: "lb") { model.markDirty() }
                    .frame(maxWidth: 120)
                Spacer()
                if let target = ql.targetLoad {
                    Text("target \(Int(target.rounded())) lb").font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .padding(10)
        .background(SBTheme.gold.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(SBTheme.gold.opacity(0.4)))
        .padding(.vertical, 2)
    }
}
