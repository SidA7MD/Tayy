#!/usr/bin/env bash
# Prepares the GitHub repository for one person: settings, develop, labels, milestones, issues, rules.
# Needs: gh (signed in as you) and jq. Safe to run again: it skips what already exists.
# Usage: scripts/setup-github.sh owner/thiyabi
set -euo pipefail
repo=${1:?usage: scripts/setup-github.sh owner/repo}
here=$(cd "$(dirname "$0")/.." && pwd)
backlog=$here/docs/backlog.json

echo "1/5 settings: develop by default, squash into it, merge commits for releases, clean messages"
if ! gh api --silent "repos/$repo/branches/develop" 2>/dev/null; then
  gh api --silent "repos/$repo/git/refs" -f ref=refs/heads/develop \
    -f sha="$(gh api "repos/$repo/git/ref/heads/main" --jq .object.sha)"
  echo "  + develop"
fi
gh api --silent -X PATCH "repos/$repo" -f default_branch=develop \
  -F allow_squash_merge=true -F allow_merge_commit=true -F allow_rebase_merge=false \
  -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=BLANK \
  -f merge_commit_title=PR_TITLE -f merge_commit_message=BLANK \
  -F delete_branch_on_merge=true -F has_wiki=false
gh api --silent -X PATCH "repos/$repo" -F allow_auto_merge=true 2>/dev/null || echo "  auto-merge is not available on your plan, which is fine"

echo "2/5 labels"
while IFS='|' read -r name color text; do
  gh label create "$name" --repo "$repo" --color "$color" --description "$text" --force >/dev/null
done <<'LABELS'
area:api|101624|Backend
area:web|2B6C99|Admin and public pages
area:mobile|8A5A12|Flutter apps
area:infra|5D5C5A|Servers, CI, backups
area:design|B0672F|Screens to draw
area:ops|3F6B4F|Accounts, partners, papers
bug|B3363E|Something behaves wrongly
blocked|D9A441|Waiting for someone else
LABELS

echo "3/5 milestones, one per phase"
have=$(gh api --paginate "repos/$repo/milestones?state=all" --jq '.[].title')
jq -r '.milestones[] | [.title, .description] | @tsv' "$backlog" | while IFS=$'\t' read -r title text; do
  if ! grep -Fxq "$title" <<<"$have"; then
    gh api --silent "repos/$repo/milestones" -f title="$title" -f description="$text"
    echo "  + $title"
  fi
done

echo "4/5 issues"
have=$(gh issue list --repo "$repo" --state all --limit 500 --json title --jq '.[].title')
jq -r '.issues[] | [.title, .milestone, (.labels | join(",")), .done, .id] | @tsv' "$backlog" |
while IFS=$'\t' read -r title milestone labels finish id; do
  if ! grep -Fxq "$title" <<<"$have"; then
    gh issue create --repo "$repo" --title "$title" --milestone "$milestone" --label "$labels" \
      --body "**Done when**"$'\n\n'"$finish"$'\n\n'"Task $id in docs/07-phases.md" >/dev/null </dev/null
    echo "  + $id $title"
    sleep "${PAUSE:-1}" # GitHub limits how fast one person may create content
  fi
done

echo "5/5 rules on develop and main (a private repository needs GitHub Pro)"
# Both: pull request with 0 approvals, gate green, no force push, no deletion.
# develop takes squash merges and keeps a straight line; main takes merge commits from develop.
rules() { # branch, merge method, "linear" or not
  local linear=''
  if [ "$3" = linear ]; then linear='{ "type": "required_linear_history" },'; fi
  cat <<JSON
{ "name": "$1", "target": "branch", "enforcement": "active",
  "conditions": { "ref_name": { "include": ["refs/heads/$1"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    $linear
    { "type": "pull_request", "parameters": {
        "required_approving_review_count": 0, "dismiss_stale_reviews_on_push": false,
        "require_code_owner_review": false, "require_last_push_approval": false,
        "required_review_thread_resolution": false, "allowed_merge_methods": ["$2"] } },
    { "type": "required_status_checks", "parameters": {
        "strict_required_status_checks_policy": false,
        "required_status_checks": [{ "context": "gate" }] } } ] }
JSON
}
have=$(gh api "repos/$repo/rulesets" --jq '.[].name' 2>/dev/null || true)
for spec in "develop squash linear" "main merge any"; do
  read -r branch method line <<<"$spec"
  if grep -Fxq "$branch" <<<"$have"; then
    echo "  $branch: already there"
  elif rules "$branch" "$method" "$line" | gh api --silent "repos/$repo/rulesets" --input - 2>/dev/null; then
    echo "  $branch: done"
  else
    echo "  $branch: GitHub refused, not available on your plan. The local hooks still protect it."
  fi
done
