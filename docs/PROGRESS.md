# KoliKaja for iOS – progress

Status legend: `[ ]` not started · `[~]` in progress · `[x]` done and verified · `[!]` done but NOT verified (reason given)

## Phase 0 – Repository setup (2026-11-26)
- [x] Repository created from `apps/ios` of madarlevi/kolikaja (D-06): `CLAUDE.md`, skills
      (`ios-swiftui-conventions`, `api-contract`, `legal-audit`), `security-reviewer` subagent, settings and
      secret-file hook, README, SECURITY.md (contact `TODO(operator)`), `.gitignore`, `.gitattributes`,
      `.swiftlint.yml`.
- [x] LICENSE: official GNU AGPL-3.0 text downloaded with curl from https://www.gnu.org/licenses/agpl-3.0.txt
      (34 523 bytes, SHA-256 `0d96a4ff68ad6d4b6f1f30f713b18d5184912ba8dd389f86aa7710db079abcb0`, identical in
      all three repositories).
- [x] Agent permissions: `.claude/settings.json` allows no `git push`, `cat` or `find` shortcuts and denies force
      pushes, branch/refspec deletion, remote rewiring and repository/release deletion (madarlevi/kolikaja D-12,
      tightened after the security re-run of 2026-11-28).
- [x] Contract pinned: `api-version.txt` = `v0.1.0`, `api-contract.sha256` =
      `90dc14413a731e0b943d4987c515d3db703b733915d50e4ac08f77c4e2a1f859`.
- [x] Generated Swift package `KoliKajaAPI/` (OpenAPI Generator 7.28.0, `swift6`; 177 source files);
      generation verified deterministic locally.
- [x] CI (`.github/workflows/ci.yml`): contract download + checksum + regeneration diff, `swift build` of the
      generated package on macOS, gitleaks, actionlint verified green (verification log); app job (SwiftLint,
      xcodebuild build and test on an iOS simulator) skipped until the Xcode project exists.

## Phase 6 – iOS application (not started; do not start before the maintainer asks)
- [ ] Xcode project (`KoliKaja.xcodeproj`, scheme `KoliKaja`), local package `KoliKajaAPI`, SwiftLint
- [ ] Core: API client actor (single refresh task), Keychain token store, environment container
- [ ] Features from madarlevi/kolikaja SPEC §9 (same essentials as Android) and About / Legal
- [ ] Localization (Hungarian default, English), exact rating labels, dark appearance
- [ ] Tests (unit, view model)
- [ ] Build and test verification in CI (run URL)
- [ ] Security gate: CI green + `security-reviewer` subagent, no open high/critical findings
- [ ] Legal: THIRD_PARTY_LICENSES for Swift packages, About screen audit, App Store distribution question

## GitLab backup mirror and GitLab CI (2026-11-30, I-06)
- [x] `.github/workflows/mirror.yml` pushes each pushed branch and tag to gitlab.com/madarlevi/kolikaja-ios with the
  repository secret `GITLAB_MIRROR_TOKEN`; `.gitlab-ci.yml` mirrors the Linux-capable CI jobs (contract, gitleaks, actionlint; macOS jobs not ported (no macOS runners on the Free tier)).
- Lint: GitLab CI lint API (`projects/madarlevi%2Fkolikaja-ios/ci/lint`) answers `valid: true`; actionlint passes on the GitHub workflows.
- **Not verified** until the maintainer verifies the GitLab account (identity verification) and adds `GITLAB_MIRROR_TOKEN`;
  no GitLab pipeline or mirror push has run yet.

## Open items for the maintainer
1. Security contact for SECURITY.md (`TODO(operator)`).
2. App Store distribution and the AGPL: decide before the first App Store release (legal question, not a
   technical one; no recommendation is made here).
3. `jq` is needed for `.claude/hooks/block-secret-files.sh`; without it the hook does nothing.

## Verification log
| Date | Step | Result |
|------|------|--------|
| 2026-11-26 | Client generation (local, Windows, OpenAPI Generator 7.28.0, `swift6`) | PASS: 177 Swift files, Package.swift, VERSION; repeated run gives an identical tree hash; no CR line endings; no timestamps. |
| 2026-11-26 | Compile the generated package / app build | NOT VERIFIED locally (no macOS); verified by CI, see below. |
| 2026-11-28 | First CI run (initial push to `main`): https://github.com/madarlevi/kolikaja-ios/actions/runs/46130334033 | Contract job PASS: downloaded `openapi-v0.1.0.yaml` from the madarlevi/kolikaja release, checksum matches, the client regenerated on Linux is identical to the committed `KoliKajaAPI/` (generated on Windows), so generation is deterministic across platforms; actionlint PASS; `swift build` of the generated package on `macos-latest` PASS; iOS app job skipped (no Xcode project yet). gitleaks could not run: on the first push to an empty repository gitleaks-action scans `<first commit>^..<head>` and the root commit has no parent (git error; "no leaks found in partial scan"). |
| 2026-11-28 | Full CI run (`workflow_dispatch`, whole history): https://github.com/madarlevi/kolikaja-ios/actions/runs/46130436654 | PASS: gitleaks over the whole history, contract and client check, `swift build` of the generated package on macOS, actionlint; iOS app job skipped (no Xcode project yet). Later pushes have a valid range, so the first-push problem does not recur. |
