#!/usr/bin/env bash
# Prints api=true|false, web=..., mobile=..., contract=... for the files changed between two commits.
# An area only counts once its project file exists, so CI stays green while the repository is young.
set -euo pipefail
files=$(git diff --name-only "$1" "$2")
area() { # name, pattern, file that proves the project exists
  local hit=false
  if grep -Eq "$2" <<<"$files" && compgen -G "$3" >/dev/null; then hit=true; fi
  echo "$1=$hit"
}
shared='^(\.github/workflows/ci\.yml|scripts/changed-areas\.sh)$'
area contract "^docs/openapi\.yaml$|$shared" 'docs/openapi.yaml'
area api      "^api/|^infra/seed/|^docs/openapi\.yaml$|$shared" 'api/*.slnx'
area web      "^web/|^docs/openapi\.yaml$|$shared" 'web/package.json'
area mobile   "^mobile/|^docs/openapi\.yaml$|$shared" 'mobile/pubspec.yaml'
