#!/usr/bin/env bash
# Fails when a commit in the range, or the pull request text, credits an AI tool.
# Usage: scripts/check-authorship.sh <base> <head>      (PR_TITLE and PR_BODY are optional)
set -euo pipefail
base=$1 head=$2
ai='claude|anthropic|copilot|cursoragent|openai|codex|gemini-code'
credit="^[[:space:]]*((co-authored-by|assisted-by|generated-by|signed-off-by):.*($ai)|(🤖[[:space:]]*)?(generated|created|written) (with|by) \[?(claude|copilot|cursor|codex)|claude-session:|https://claude\.ai/code/)"
bad=0
for sha in $(git rev-list "$base..$head"); do
  who=$(git show -s --format='%an <%ae> / %cn <%ce>' "$sha")
  if grep -Eiq "$ai" <<<"$who"; then
    echo "::error::${sha:0:8} is authored or committed by $who"; bad=1
  fi
  if git show -s --format=%B "$sha" | grep -Eiq "$credit"; then
    echo "::error::${sha:0:8} has an AI credit line in its message"; bad=1
  fi
done
if printf '%s\n%s\n' "${PR_TITLE:-}" "${PR_BODY:-}" | grep -Eiq "$credit"; then
  echo "::error::the pull request text has an AI credit line"; bad=1
fi
[ "$bad" = 0 ] && echo "authorship: every commit is yours"
exit "$bad"
