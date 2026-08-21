# StructuralBalanceKit

Structural balance assessment: Poliquin ratios, McGill core endurance tests, and ATG
(Athletic Truth Group) load standards, with a pure deterministic compute layer and a
ready-made SwiftUI assessment flow.

## Components

<!-- SCREENSHOTS:START -->
| Component | Preview |
| --- | --- |
| `BalanceBar` | ![BalanceBar](Docs/img/balance-bar.png) |
| `StructuralBalanceView` | ![StructuralBalanceView](Docs/img/structural-balance-view.png) |
<!-- SCREENSHOTS:END -->

## Requirements

- iOS 17+ / macOS 14+
- Swift 5.9+

## Installation

```swift
.package(url: "https://github.com/sphericalwave/StructuralBalanceKit.git", branch: "main")
```

## Overview

- `BalanceEngine` — the deterministic compute layer; pure functions only (no SwiftUI, no HealthKit, no `Date.now`)
- `BalanceStatus` — a computed balance verdict
- `PoliquinRatio` / `RatioType` / `PoliquinResult` — Poliquin strength-ratio standards and results
- `McGillTimes` / `McGillMetric` / `McGillResult` — McGill core endurance test scoring
- `ATGStandard` / `ATGSection` / `ATGLoadSite` / `ATGTarget` / `QLResult` — ATG load standards and quad/lateral (QL) results
- `ReferenceLifts` / `RefLift` — reference lift values used as inputs
- `GppSkillSeed` / `StandardsCatalog` — seed data and standards lookup
- `AssessmentStore` / `AssessmentSnapshot` / `InMemoryAssessmentStore` — persistence-agnostic assessment storage (host apps supply their own store)
- `SBAssessmentModel` — `ObservableObject` driving the assessment flow
- `StructuralBalanceView`, `ATGBatteryView`, `CoreQLView`, `BalanceBar`, `RatioGroupView`, `ReferenceInputView`, `SBHistoryView`, `WeakLinkSummaryView`, `SBChips`, `SBNumberField` — SwiftUI assessment UI
- `SBTheme` — theming for the assessment UI

## Dependencies

None.
