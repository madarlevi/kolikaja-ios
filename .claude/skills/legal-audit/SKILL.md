---
name: legal-audit
description: Use when changing LICENSE, SECURITY.md, README license or trademark notes, SPDX headers, Swift package dependencies, the About / Legal screen, or before a release. Runs the licensing consistency checklist for the iOS repository.
---

# Legal and licensing audit (iOS repository)

These checks compare files for consistency. They are not legal advice and must not claim legal compliance.
Do not invent legal entities, addresses, contacts or registrations; use `TODO(operator)`.

## Checklist
1. `LICENSE` is the unmodified FSF AGPL-3.0 text (fetched from https://www.gnu.org/licenses/agpl-3.0.txt).
   Its SHA-256 equals the value recorded in `docs/PROGRESS.md` and in madarlevi/kolikaja.
2. License identifier is `AGPL-3.0-only` everywhere (README, SPDX headers, About screen).
3. Copyright holder and year: `Copyright (C) <year> madarlevi`, consistent with madarlevi/kolikaja.
4. Every source file that supports comments (`.swift`, `.sh`, `.yml`, `.plist` where practical) has the SPDX
   header; generated files under `KoliKajaAPI/` are covered by `KoliKajaAPI/README.md` instead.
5. The About / Legal screen shows the copyright, the AGPL notice, the instance's `source_code_url` and a link to
   `TRADEMARKS.md` of madarlevi/kolikaja. No ® symbol (no registration is verified).
6. Every Swift package dependency is listed with name, version, SPDX license identifier and source URL in
   `THIRD_PARTY_LICENSES.md` (phase 7). Flag unknown or AGPL-incompatible licenses; proprietary or analytics
   SDKs are not allowed without explicit justification.
7. App Store distribution and the AGPL: record the maintainer's decision before the first App Store release
   (open question; this checklist does not decide it).
8. `SECURITY.md` contact is `TODO(operator)` until the maintainer provides one.
9. No unsupported claims ("compliant", "certified", "registered trademark", "guarantee", "fully secure").

## Output
Record results with date, PASS / FAIL / NOT CHECKED per item and open `TODO(operator)` items in
`docs/PROGRESS.md`.
