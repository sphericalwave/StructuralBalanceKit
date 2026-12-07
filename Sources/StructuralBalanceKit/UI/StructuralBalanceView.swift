//
//  StructuralBalanceView.swift
//  StructuralBalanceKit
//
//  Public entry point. A strength-balance diagnostic: reference inputs, ranked
//  weak links, the five Poliquin groups, core/QL, and the ATG battery.
//

import SwiftUI

public struct StructuralBalanceView: View {
    private let store: any AssessmentStore
    @State private var model = SBAssessmentModel()
    @State private var showSaved = false
    private let embedsNavigationStack: Bool

    /// - Parameter embedsNavigationStack: false when pushing this onto the
    ///   host app's own `NavigationStack` (a stack inside a stack isn't
    ///   supported); true when it's a tab or sheet root.
    public init(store: any AssessmentStore, embedsNavigationStack: Bool = true) {
        self.store = store
        self.embedsNavigationStack = embedsNavigationStack
    }

    public var body: some View {
        if embedsNavigationStack {
            NavigationStack { content }
        } else {
            content
        }
    }

    private var content: some View {
        Group {
            List {
                ReferenceInputView(model: model)

                WeakLinkSummaryView(weakLinks: model.weakLinks)

                if model.hasReference {
                    ForEach(StandardsCatalog.poliquinGroups, id: \.self) { group in
                        RatioGroupView(group: group, model: model)
                    }
                } else {
                    Section {
                        Text("Enter your back squat or bench to see where your chain is under-built.")
                            .font(.callout).foregroundStyle(.secondary)
                    }
                }

                CoreQLView(model: model)
                ATGBatteryView(model: model)

                FootnoteView()
            }
            .sbGroupedListStyle()
            .navigationTitle("Structural Balance")
            .navigationBarTitleDisplayModeInline()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { commit() }
                        .disabled(!model.isDirty)
                }
                ToolbarItem(placement: .primaryAction) {
                    NavigationLink {
                        SBHistoryView(history: store.history())
                    } label: {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                    }
                    .accessibilityLabel("Balance history")
                }
            }
            .overlay(alignment: .bottom) { savedToast }
            .onAppear(perform: hydrate)
        }
    }

    private func hydrate() {
        if let latest = store.loadLatest() {
            model.hydrate(from: latest)
        } else if let bw = store.suggestedBodyweight() {
            model.bodyweight = bw
        }
    }

    private func commit() {
        store.save(model.snapshot())
        model.isDirty = false
        withAnimation { showSaved = true }
        Task {
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            withAnimation { showSaved = false }
        }
    }

    @ViewBuilder private var savedToast: some View {
        if showSaved {
            Label("Assessment saved", systemImage: "checkmark.circle.fill")
                .font(.callout.weight(.semibold))
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(.thinMaterial, in: Capsule())
                .padding(.bottom, 12)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

private struct FootnoteView: View {
    var body: some View {
        Section {
            Text(StandardsCatalog.footnote)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

private extension View {
    /// Inline title on iOS; no-op on macOS (where the modifier is unavailable).
    @ViewBuilder func navigationBarTitleDisplayModeInline() -> some View {
        #if os(iOS)
        self.navigationBarTitleDisplayMode(.inline)
        #else
        self
        #endif
    }

    /// Grouped list on iOS; the platform default on macOS.
    @ViewBuilder func sbGroupedListStyle() -> some View {
        #if os(iOS)
        self.listStyle(.insetGrouped)
        #else
        self
        #endif
    }
}

#if DEBUG
#Preview("StructuralBalanceView") {
    StructuralBalanceView(store: StructuralBalanceKitSamples.store)
}
#endif
