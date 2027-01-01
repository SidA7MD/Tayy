#!/usr/bin/env bash
# Rebuilds mobile/packages/thiyabi_api from docs/openapi.yaml. Run it after every change of the contract.
# Needs Node 22+, Java 11+ (Android Studio brings one) and Flutter. Version and options: openapitools.json.
set -euo pipefail
cd "$(dirname "$0")/.."
npx --yes @openapitools/openapi-generator-cli@2.45.0 generate
cd mobile/packages/thiyabi_api
dart run build_runner build --delete-conflicting-outputs
dart format . >/dev/null
