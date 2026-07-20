//
//  ATGBatteryView.swift
//  StructuralBalanceKit
//
//  The ATG standards as two owned/not-owned checklists (lower + upper) with
//  computed target loads and per-section counts.
//

import SwiftUI

struct ATGBatteryView: View {
    @Bindable var model: SBAssessmentModel

    var body: some View {
        section(.lower, title: "ATG standards — lower body")
        section(.upper, title: "ATG standards — upper body")
    }

    private func section(_ which: ATGSection, title: String) -> some View {
        let rows = StandardsCatalog.atg.filter { $0.section == which }
        let owned = rows.filter { model.atgOwned.contains($0.id) }.count
        return Section {
            ForEach(rows) { std in
                ATGRow(std: std,
                       target: BalanceEngine.atgTarget(std, bodyweight: model.bodyweight),
                       owned: model.atgOwned.contains(std.id),
                       toggle: { toggle(std.id) })
            }
        } header: {
            HStack {
                Text(title)
                Spacer()
                Text("\(owned)/\(rows.count) owned").foregroundStyle(.secondary)
            }
        }
    }

    private func toggle(_ id: String) {
        if model.atgOwned.contains(id) { model.atgOwned.remove(id) }
        else { model.atgOwned.insert(id) }
        model.markDirty()
    }
}

private struct ATGRow: View {
    let std: ATGStandard
    let target: ATGTarget
    let owned: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: owned ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(owned ? .green : .secondary)
                    .font(.title3)
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(std.name).font(.subheadline.weight(.medium))
                        if let tag = std.tag {
                            TagChip(tag: tag, priority: std.priority)
                        }
                    }
                    Text(target.text)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(target.bodyweightMissing ? .secondary : .primary)
                    if !std.detail.isEmpty {
                        Text(std.detail).font(.caption2).foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 4)
            .frame(minHeight: 44, alignment: .center)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(std.name), target \(target.text)")
        .accessibilityValue(owned ? "owned" : "not owned")
        .accessibilityAddTraits(owned ? [.isButton, .isSelected] : .isButton)
    }
}
