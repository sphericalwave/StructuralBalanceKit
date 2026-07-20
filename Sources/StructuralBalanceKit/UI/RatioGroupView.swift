//
//  RatioGroupView.swift
//  StructuralBalanceKit
//
//  One Poliquin group as a Section of scored rows. Each row: name + sublabel,
//  tag chips, the balance bar, an input, and the target band + status chip.
//

import SwiftUI

struct RatioGroupView: View {
    let group: String
    @Bindable var model: SBAssessmentModel

    private var results: [PoliquinResult] {
        model.poliquinResults.filter { $0.ratio.group == group }
    }

    var body: some View {
        Section(group) {
            ForEach(results) { result in
                RatioRow(result: result,
                         value: binding(for: result.ratio.id),
                         referenceReady: result.expectedLo != nil,
                         missingRef: missingRefLabel(result.ratio.ref),
                         onChange: model.markDirty)
            }
        }
    }

    private func binding(for id: String) -> Binding<Double?> {
        Binding(
            get: { model.poliquinActuals[id] },
            set: { model.poliquinActuals[id] = $0 }
        )
    }

    private func missingRefLabel(_ ref: RefLift) -> String {
        switch ref {
        case .squat:     return "Enter back squat"
        case .bench:     return "Enter bench"
        case .closeGrip: return "Enter bench or close-grip"
        }
    }
}

private struct RatioRow: View {
    let result: PoliquinResult
    @Binding var value: Double?
    let referenceReady: Bool
    let missingRef: String
    let onChange: () -> Void

    private var ratio: PoliquinRatio { result.ratio }

    private var targetText: String? {
        guard let lo = result.expectedLo, let hi = result.expectedHi else { return nil }
        return "\(Int(lo.rounded()))–\(Int(hi.rounded())) lb"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Title line + tags
            HStack(alignment: .firstTextBaseline) {
                Text(ratio.name).font(.subheadline.weight(.medium))
                if let tag = ratio.tag {
                    TagChip(tag: tag, priority: ratio.priority)
                }
                Spacer()
                StatusChip(status: result.status)
            }
            if let sub = ratio.subLabel {
                Text(sub).font(.caption2).foregroundStyle(.secondary)
            }

            if referenceReady {
                BalanceBar(result: result)
                HStack {
                    SBNumberField(placeholder: "0", value: $value, suffix: "lb", onChange: onChange)
                        .frame(maxWidth: 120)
                    Spacer()
                    if let targetText {
                        Text("target \(targetText)")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            } else {
                Text(missingRef)
                    .font(.caption).foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
            }
        }
        .padding(.vertical, 2)
    }
}
