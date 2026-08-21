#if DEBUG
import Foundation

/// Shared sample data for `#Preview` blocks and the README screenshot
/// generator (`ScreenshotGenTests`). DEBUG-only: never in release builds.
enum StructuralBalanceKitSamples {
    /// Front-squat ratio evaluated slightly under its target band → a
    /// status-coloured marker for `BalanceBar`.
    static var sampleResult: PoliquinResult {
        let ratio = StandardsCatalog.poliquin[0]
        let lifts = ReferenceLifts(bodyweight: 200, backSquat: 315)
        return BalanceEngine.evaluate(ratio, input: 245, lifts: lifts)
    }

    @MainActor static var store: InMemoryAssessmentStore {
        InMemoryAssessmentStore(
            records: [AssessmentSnapshot(bodyweight: 200, backSquat: 315, bench: 225)],
            suggestedBodyweight: 200)
    }
}
#endif
