#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 madarlevi
#
# Regenerates the Swift API client package in KoliKajaAPI/ from the KoliKaja contract
# release pinned in api-version.txt. The release asset must match api-contract.sha256.
#
#   scripts/gen-client.sh                        download the release asset, verify, regenerate
#   KOLIKAJA_SPEC=<file> scripts/gen-client.sh   use a local copy (still checksum-verified)
#
# Generated and committed: KoliKajaAPI/Package.swift, KoliKajaAPI/Sources/** and
# KoliKajaAPI/.openapi-generator/VERSION. Never edit them; change the contract in
# madarlevi/kolikaja, release it, bump api-version.txt and api-contract.sha256, run this script.
set -euo pipefail
cd "$(dirname "$0")/.."

generator_cli_version="$(sed -n 's/.*"cliVersion": *"\([^"]*\)".*/\1/p' openapitools.json)"
version="$(tr -d '[:space:]' < api-version.txt)"
if ! [[ "$version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "api-version.txt must contain a release tag vX.Y.Z, got '$version'" >&2
  exit 1
fi
asset="openapi-${version}.yaml"
spec="${KOLIKAJA_SPEC:-build/contract/${asset}}"
mkdir -p build/contract
if [ -z "${KOLIKAJA_SPEC:-}" ]; then
  curl -fsSL --retry 3 -o "$spec" \
    "https://github.com/madarlevi/kolikaja/releases/download/${version}/${asset}"
fi

expected="$(awk '{print $1}' api-contract.sha256)"
actual="$(sha256sum "$spec" | awk '{print $1}')"
if [ "$expected" != "$actual" ]; then
  echo "contract checksum mismatch for ${asset}: expected ${expected}, got ${actual}" >&2
  exit 1
fi

tmp="build/generated-client"
rm -rf "$tmp"
npx --yes "@openapitools/openapi-generator-cli@${generator_cli_version}" generate \
  --input-spec "$spec" \
  --generator-name swift6 \
  --library urlsession \
  --output "$tmp" \
  --global-property apiDocs=false,modelDocs=false,apiTests=false,modelTests=false \
  --additional-properties projectName=KoliKajaAPI,responseAs=AsyncAwait,useSPMFileStructure=true,swiftPackagePath=Sources,hideGenerationTimestamp=true \
  > build/generate-client.log 2>&1 || { cat build/generate-client.log >&2; exit 1; }

rm -rf KoliKajaAPI/Sources KoliKajaAPI/Package.swift KoliKajaAPI/.openapi-generator
mkdir -p KoliKajaAPI/.openapi-generator
cp -R "$tmp/Sources" KoliKajaAPI/
cp "$tmp/Package.swift" KoliKajaAPI/Package.swift
cp "$tmp/.openapi-generator/VERSION" KoliKajaAPI/.openapi-generator/VERSION
echo "regenerated KoliKajaAPI from ${asset} (sha256 ${actual}), generator $(cat KoliKajaAPI/.openapi-generator/VERSION)"
