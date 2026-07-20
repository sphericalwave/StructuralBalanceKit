//
//  SBNumberField.swift
//  StructuralBalanceKit
//
//  A compact decimal entry bound to an optional Double. Empty text ⇒ nil,
//  so an untouched field reads as "no input" rather than 0.
//

import SwiftUI

struct SBNumberField: View {
    let placeholder: String
    @Binding var value: Double?
    var suffix: String? = nil
    var onChange: () -> Void = {}

    @FocusState private var focused: Bool

    private var text: Binding<String> {
        Binding(
            get: {
                guard let value else { return "" }
                return value == value.rounded()
                    ? String(Int(value))
                    : String(format: "%g", value)
            },
            set: { newText in
                let cleaned = newText.replacingOccurrences(of: ",", with: ".")
                value = cleaned.isEmpty ? nil : Double(cleaned)
                onChange()
            }
        )
    }

    var body: some View {
        HStack(spacing: 4) {
            TextField(placeholder, text: text)
                #if os(iOS)
                .keyboardType(.decimalPad)
                #endif
                .multilineTextAlignment(.trailing)
                .focused($focused)
            if let suffix {
                Text(suffix).foregroundStyle(.secondary).font(.callout)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { focused = true }
    }
}
