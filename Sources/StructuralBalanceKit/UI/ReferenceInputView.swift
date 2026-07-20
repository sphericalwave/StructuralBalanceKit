//
//  ReferenceInputView.swift
//  StructuralBalanceKit
//
//  The four maxes every ratio keys off. Close-grip shows a 93%-of-bench
//  placeholder so an empty field still reads as "we'll assume this".
//

import SwiftUI

struct ReferenceInputView: View {
    @Bindable var model: SBAssessmentModel

    private func row(_ label: String, _ binding: Binding<Double?>, placeholder: String = "0") -> some View {
        LabeledContent(label) {
            SBNumberField(placeholder: placeholder, value: binding, suffix: "lb") {
                model.markDirty()
            }
        }
    }

    private var closeGripPlaceholder: String {
        if let bench = model.bench {
            return "\(Int((bench * 0.93).rounded()))"
        }
        return "0"
    }

    var body: some View {
        Section {
            row("Bodyweight", $model.bodyweight)
            row("Back squat 1RM", $model.backSquat)
            row("Bench 1RM", $model.bench)
            row("Close-grip bench 1RM", $model.closeGrip, placeholder: closeGripPlaceholder)
        } header: {
            Text("Reference lifts")
        } footer: {
            if model.closeGrip == nil, model.bench != nil {
                Text("Close-grip assumed at 93% of bench until you enter it.")
            }
        }
    }
}
