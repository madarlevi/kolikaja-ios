# kolikaja-ios – agent instructions

## Project
Native iOS client of KoliKaja, the self-hostable multi-dormitory food menu and community rating platform.
The API, the web app, the contract and the design documents live in madarlevi/kolikaja. This repository
contains only the iOS app and its generated API client package.

## Source of truth (read in this order at the start of each session)
1. `docs/DECISIONS.md` – iOS decisions; project-wide decisions are in madarlevi/kolikaja `docs/DECISIONS.md`
   and override this repository where they conflict.
2. `docs/ARCHITECTURE.md` – iOS architecture.
3. `docs/PROGRESS.md` – current state, open items, verification status. Update after every work unit.
4. madarlevi/kolikaja: `docs/ARCHITECTURE.md` (API behaviour, auth, tenant rules), `docs/DESIGN.md` (UI
   direction), `docs/api/openapi.yaml` of the pinned release.

## Stack
Swift (latest stable), SwiftUI, URLSession with async/await, Swift Concurrency (actors where state is shared),
Keychain for tokens, `PhotosPicker` for photo selection, Observation (`@Observable`, minimum iOS 17).
Localization via `Localizable.xcstrings` (Hungarian and English). Generated API client: Swift package
`KoliKajaAPI/` (OpenAPI Generator `swift6`, URLSession, async/await).

## Layout
```
KoliKajaAPI/            generated Swift package (Package.swift, Sources/**; never edit)
KoliKaja/App/           app entry, environment, dependency container
KoliKaja/Core/Network/  API client wrapper (uses KoliKajaAPI), token refresh, error mapping
KoliKaja/Core/Auth/     Keychain token store, session manager
KoliKaja/Features/<Name>/  Views, ViewModels, Services
KoliKaja/Resources/     Localizable.xcstrings, assets
KoliKajaTests/
scripts/gen-client.sh   regenerates KoliKajaAPI from the pinned contract release
api-version.txt, api-contract.sha256  pinned contract release and its checksum
```

## Rules
- **Contract:** the API contract comes only from a madarlevi/kolikaja release pinned in `api-version.txt`
  (checksum in `api-contract.sha256`). Use the `api-contract` skill. Never hand-edit `KoliKajaAPI/`.
- **Tokens** only in Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` or stricter. Never in
  UserDefaults, plist files or logs. One shared refresh task; a refresh token is never sent twice.
- **No secrets in the app.** Never embed an API key or any credential; the app is public software.
- No hardcoded user-facing strings. Use `String(localized:)` with keys. The five rating labels must match
  `docs/DECISIONS.md` of madarlevi/kolikaja exactly (UTF-8).
- Every screen: loading, empty, error and offline states.
- ATS stays enabled (no `NSAllowsArbitraryLoads`).
- Respect Dynamic Type, VoiceOver labels, Reduce Motion, and dark mode (dark by default per `docs/DESIGN.md`).
- Native navigation (`NavigationStack`), native sheets, `PhotosPicker`; camera through a
  `UIImagePickerController` wrapper if camera upload is included.
- Photo upload: resize, convert to JPEG and strip EXIF before sending.
- **No telemetry**, analytics or crash-reporting SDKs without explicit user consent.
- Out of scope: push notifications (extension point only), payments, AI features.

## Git workflow
Conventional Commits. Push only to madarlevi/kolikaja-ios (GitHub, primary) and to the backup gitlab.com/madarlevi/kolikaja-ios, and the latter only through `.github/workflows/mirror.yml` or for the initial copy (I-06). CI secrets: `GITHUB_TOKEN` and `GITLAB_MIRROR_TOKEN` (mirror workflow only). The first commit on the empty default branch went
directly to `main`; every later change goes through a feature branch and a pull request, squash-merged after
CI is green. Never force-push, rewrite published history, delete branches, tags, releases or the repository,
or change repository settings beyond description and topics.

## Commands
- `scripts/gen-client.sh` – regenerate the client (CI fails if the committed client differs).
- `swift build --package-path KoliKajaAPI` – compile the generated client (macOS; CI runs it).
- `xcodebuild -scheme KoliKaja -destination 'platform=iOS Simulator,...' build test` – once the Xcode
  project exists (phase 6).
- The local environment has no macOS/Xcode; GitHub Actions (`macos-latest`) is the verification environment.
  Never claim the app builds without a green CI run whose URL is recorded in `docs/PROGRESS.md`.

## Security gate
At the end of every phase: CI green (including gitleaks and the client checks), and the `security-reviewer`
subagent has reviewed the changes. No high or critical finding may stay open; medium and low findings are
fixed or recorded with a reason in `docs/DECISIONS.md`.

## Licensing and legal
- License: GNU AGPL-3.0-only. `LICENSE` is the unmodified FSF text (SHA-256 recorded in `docs/PROGRESS.md`).
- Every source file that supports comments starts with `SPDX-License-Identifier: AGPL-3.0-only` and
  `Copyright (C) <year> madarlevi`. Generated client files are covered by `KoliKajaAPI/README.md` instead.
- About / Legal screen: copyright, AGPL notice, the instance's `source_code_url` from `GET /meta`, and a link
  to `TRADEMARKS.md` of madarlevi/kolikaja. Do not invent contacts or legal entities; use `TODO(operator)`.
- Use the `legal-audit` skill when licensing, headers, dependencies or the About screen change.
