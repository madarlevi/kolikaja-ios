---
name: ios-swiftui-conventions
description: Use when building or changing the iOS app (Swift, SwiftUI): architecture, Swift Concurrency networking with the generated URLSession client, Keychain token storage, navigation, localization, accessibility, photo upload and tests.
---

# iOS (Swift / SwiftUI) conventions

## Architecture
- Views are thin. View models use the Observation framework (`@Observable`, minimum iOS 17) and own state; they call services.
- Services: protocols with a concrete implementation on top of the generated `KoliKajaAPI` package and a mock for tests. Dependencies injected through an environment container.
- Feature folders under `Features/<Name>/` with `Views`, `ViewModel`, `Models`.
- Information architecture and components follow madarlevi/kolikaja `docs/DESIGN.md` (four tabs, poster cards, one-tap rating control).

## Networking
- `URLSession` with `async/await` through the generated client (`KoliKajaAPI/`, `scripts/gen-client.sh`). Never edit generated files.
- One `APIClient` actor holds mutable state (tokens, refresh). Token refresh: a single in-flight refresh task shared by concurrent requests; a refresh token is never sent twice.
- Dates: RFC 3339 with fractional seconds accepted.
- Timeouts: request 30s, resource 120s for uploads.
- Errors map to domain cases: offline, unauthorized, forbidden, notFound, validation, server. Map the API's `error.code` to localized strings; never show `error.message` to users; show `request_id` in error views.
- The server URL is configurable so the app can connect to any compatible self-hosted instance.

## Token storage
- Keychain Services generic password items with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` or stricter.
- Never in `UserDefaults`, plist files, or logs. Clear on logout (after `POST /auth/logout`).

## Navigation and UI
- `NavigationStack` with typed paths; `TabView` for the main sections; sheets for create and edit.
- Dynamic Type, VoiceOver labels, Reduce Motion respected, dark mode by default with the colour tokens of `docs/DESIGN.md`.
- Localization: `Localizable.xcstrings` with English and Hungarian. No hardcoded strings. The rating labels are localized strings with the exact text from madarlevi/kolikaja `docs/DECISIONS.md`.
- Every screen: loading, empty, error (with retry), offline states.

## Photos and camera
- `PhotosPicker` for library selection. Camera capture via a `UIViewControllerRepresentable` wrapper if included; request camera permission with a usage description in Hungarian and English.
- Strip EXIF and downscale before upload; never upload original full-resolution files by default. Upload with the presigned POST policy returned by the API.

## Security settings
- App Transport Security enabled. No `NSAllowsArbitraryLoads`.
- Entitlements minimal. No background modes unless needed.

## Build and quality
- GitHub Actions (`macos-latest`) is the build environment: SwiftLint, `swift build --package-path KoliKajaAPI`, and `xcodebuild build test` on an available iOS simulator once the Xcode project exists.
- Never claim the app compiles without a green CI run.
