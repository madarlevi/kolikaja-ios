# KoliKaja for iOS – decision log

Project-wide decisions are in madarlevi/kolikaja `docs/DECISIONS.md` (D-01…D-11, T-01…) and override this
file where they conflict. iOS-specific decisions are added here with a date and a reason.

| # | Date | Decision | Reason |
|---|------|----------|--------|
| I-01 | 2026-11-26 | The iOS app lives in this repository (moved from `apps/ios` of madarlevi/kolikaja). | Maintainer decision D-06 (repository split). |
| I-02 | 2026-11-26 | Contract pinned by release tag (`api-version.txt`) **and** SHA-256 (`api-contract.sha256`). | D-09 pins the version; the checksum also detects a replaced release asset. |
| I-03 | 2026-11-26 | OpenAPI Generator 7.28.0 via the npm wrapper 2.44.0, generator **`swift6`** (not `swift5`), library `urlsession`, async/await, output as Swift package `KoliKajaAPI/`. | OpenAPI Generator 7.28.0 marks `swift5` as deprecated and recommends `swift6`; `swift6` produces a dependency-free package in Swift 6 language mode (the `swift5` output needed AnyCodable). This replaces the `swift5` mention of the former `api-contract` skill. Generation verified deterministic locally. |
| I-04 | 2026-11-26 | Minimum iOS 17, Observation (`@Observable`) view models. | Confirms madarlevi/kolikaja T-24. |
| I-05 | 2026-11-26 | CI compiles the generated package with `swift build` on `macos-latest` from the first commit; the app build job is skipped until `KoliKaja.xcodeproj` exists. | Verifies the generated client early while the workflow stays green before the Xcode project exists. |
