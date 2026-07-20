//
//  AssessmentStore.swift
//  StructuralBalanceKit
//
//  The package stays free of SwiftData: it defines a plain value snapshot and
//  a store protocol. The host app implements the protocol over its own
//  SwiftData `AssessmentRecord` (see Phase 4).
//

import Foundation

/// One timestamped, fully value-typed assessment. Loads are in the app's
/// canonical unit (pounds); McGill holds are seconds.
public struct AssessmentSnapshot: Equatable, Sendable {
    public var date: Date
    public var bodyweight: Double?
    public var backSquat: Double?
    public var bench: Double?
    public var closeGrip: Double?
    public var poliquinActuals: [String: Double]
    public var atgOwned: [String]
    public var qlLoad: Double?
    /// Keyed "ext","flex","right","left" → seconds.
    public var mcgill: [String: Double]

    public init(
        date: Date = Date(),
        bodyweight: Double? = nil,
        backSquat: Double? = nil,
        bench: Double? = nil,
        closeGrip: Double? = nil,
        poliquinActuals: [String: Double] = [:],
        atgOwned: [String] = [],
        qlLoad: Double? = nil,
        mcgill: [String: Double] = [:]
    ) {
        self.date = date
        self.bodyweight = bodyweight
        self.backSquat = backSquat
        self.bench = bench
        self.closeGrip = closeGrip
        self.poliquinActuals = poliquinActuals
        self.atgOwned = atgOwned
        self.qlLoad = qlLoad
        self.mcgill = mcgill
    }
}

@MainActor
public protocol AssessmentStore: AnyObject {
    /// Most recent saved snapshot, used to hydrate the inputs on launch.
    func loadLatest() -> AssessmentSnapshot?
    /// The full assessment history, newest first (for the trend view).
    func history() -> [AssessmentSnapshot]
    /// Commit a new snapshot.
    func save(_ snapshot: AssessmentSnapshot)
    /// A bodyweight to prefill when the athlete hasn't entered one, sourced
    /// from the host app (GPP's most-recent session bodyweight).
    func suggestedBodyweight() -> Double?
}

/// In-memory store for previews and tests.
@MainActor
public final class InMemoryAssessmentStore: AssessmentStore {
    private var records: [AssessmentSnapshot]
    private let bodyweight: Double?

    public init(records: [AssessmentSnapshot] = [], suggestedBodyweight: Double? = nil) {
        self.records = records
        self.bodyweight = suggestedBodyweight
    }

    public func loadLatest() -> AssessmentSnapshot? {
        records.max { $0.date < $1.date }
    }
    public func history() -> [AssessmentSnapshot] {
        records.sorted { $0.date > $1.date }
    }
    public func save(_ snapshot: AssessmentSnapshot) {
        records.append(snapshot)
    }
    public func suggestedBodyweight() -> Double? { bodyweight }
}
