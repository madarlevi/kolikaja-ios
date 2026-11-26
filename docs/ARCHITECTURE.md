# KoliKaja for iOS – architecture

Moved from `docs/ARCHITECTURE.md` §14 and `apps/ios/` of madarlevi/kolikaja on 2026-11-26 (repository split,
D-06 of madarlevi/kolikaja). The API, authentication, tenant rules and UI direction are defined there:
`docs/ARCHITECTURE.md` (§4 authentication and sessions, §5 authorization, §8 photo pipeline, §16 licensing
notes) and `docs/DESIGN.md`.

## 1. Stack
Swift, SwiftUI, minimum iOS 17 so view models use the Observation framework (`@Observable`); URLSession with
async/await; an actor-isolated API client with a single refresh task; Keychain storage; `PhotosPicker`;
`Localizable.xcstrings` (Hungarian and English).

## 2. Packages and targets
- `KoliKajaAPI/` – Swift package generated from the pinned contract release (OpenAPI Generator 7.28.0,
  generator `swift6`, library `urlsession`, `responseAs=AsyncAwait`, Swift 6 language mode, no external
  dependencies). The app links it as a local package.
- `KoliKaja/` app target and `KoliKajaTests/` (phase 6).

## 3. Contract pinning
`api-version.txt` holds the release tag (`v0.1.0`), `api-contract.sha256` the SHA-256 of the release asset
`openapi-v0.1.0.yaml`. `scripts/gen-client.sh` downloads the asset from the madarlevi/kolikaja release,
verifies the checksum and regenerates the package. CI runs it, fails on any difference and builds the package
on macOS.

## 4. Authentication
Native flow of the contract: `POST /auth/native/login` returns an access token (JWT, 10 minutes) and a
single-use refresh token; `POST /auth/native/refresh` rotates them. Presenting a used refresh token revokes the
whole session, so all requests share one refresh `Task` inside the API client actor. Tokens are stored as
Keychain generic passwords with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`. Logout calls
`POST /auth/logout` and deletes the Keychain items. ATS stays enabled; no certificate pinning (self-hosted
instances have their own certificates).

## 5. Photos
`PhotosPicker` (and optionally the camera); the image is downscaled, converted to JPEG without metadata and
uploaded with the presigned POST policy returned by the API, then completed through the API. HEIC is never
uploaded.

## 6. UI
Four tabs (Ma, Hét, Értesítések, Profil), meal poster cards, one-tap 1–5 rating control with the exact
Hungarian labels, community average and count on every meal, dark appearance by default — as specified in
madarlevi/kolikaja `docs/DESIGN.md`, implemented with native SwiftUI components and the shared colour tokens.
