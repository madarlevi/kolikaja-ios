# KoliKaja for iOS

Native iOS client (Swift, SwiftUI) of **KoliKaja**, the self-hostable, open-source food menu and community
rating platform for dormitories.

> **Status: pre-alpha.** This repository currently contains the project rules, the CI pipeline and the API
> client package generated from the contract release `v0.1.0`. The app itself is built in phase 6.

## How it fits together
- The API, web app, deployment and the API contract live in
  [madarlevi/kolikaja](https://github.com/madarlevi/kolikaja).
- The app talks to any compatible self-hosted KoliKaja server; the server address is configurable.
- The contract is pinned in [`api-version.txt`](api-version.txt) and verified by
  [`api-contract.sha256`](api-contract.sha256). CI downloads the release asset `openapi-<version>.yaml`,
  regenerates the Swift package [`KoliKajaAPI/`](KoliKajaAPI/) with `scripts/gen-client.sh`, fails if the
  committed package differs, and compiles it on macOS.

## Development
- Requirements (phase 6): macOS with Xcode, Node.js and a JDK (for the pinned OpenAPI Generator wrapper).
- Regenerate the client: `scripts/gen-client.sh`
- Compile the client: `swift build --package-path KoliKajaAPI`
- GitHub Actions (`macos-latest`) is the verification environment; see [`docs/PROGRESS.md`](docs/PROGRESS.md).

## Security
Please report vulnerabilities privately as described in [SECURITY.md](SECURITY.md).

## License
Copyright (C) 2026 madarlevi.

This program is free software: you can redistribute it and/or modify it under the terms of the
**GNU Affero General Public License, version 3** (`AGPL-3.0-only`), as published by the Free Software
Foundation. It is distributed WITHOUT ANY WARRANTY; see [LICENSE](LICENSE) for details. Commercial use is
permitted under the terms of the license.

The KoliKaja name and logo may be subject to separate trademark rules, which will be published in
`TRADEMARKS.md` of madarlevi/kolikaja. The AGPL license does not grant trademark rights; forks may
redistribute the code under their own names.
