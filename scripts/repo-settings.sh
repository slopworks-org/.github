#!/usr/bin/env bash
# Apply the org's merge settings and "main" ruleset to one repository,
# idempotently. What it sets: STANDARD.md → 4. Merge settings.
#
#   scripts/repo-settings.sh <repo> [required check name]...
#
#   scripts/repo-settings.sh my-repo "check / Type check & tests"
#
# The two `pr-title` checks are always required. With no extra check names,
# checks already on the existing "main" ruleset are kept. Needs `gh` signed in
# as an org admin, and `jq`.
set -euo pipefail

ORG=slopworks-org
GITHUB_ACTIONS_APP_ID=15368
DEFAULT_CHECKS=(
  "pr-title / Conventional commit title"
  "pr-title / No AI attribution"
)

if [[ $# -lt 1 ]]; then
  sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
  exit 64
fi

repo=$1
shift

if [[ $(gh api "repos/$ORG/$repo" --jq .archived) == true ]]; then
  echo "$ORG/$repo is archived; skipping." >&2
  exit 0
fi

gh api -X PATCH "repos/$ORG/$repo" --silent \
  -F allow_squash_merge=true \
  -F allow_merge_commit=false \
  -F allow_rebase_merge=false \
  -F allow_auto_merge=true \
  -F delete_branch_on_merge=true \
  -f squash_merge_commit_title=PR_TITLE \
  -f squash_merge_commit_message=PR_BODY
echo "$ORG/$repo: merge settings applied"

existing_id=$(gh api "repos/$ORG/$repo/rulesets" --jq '.[] | select(.name == "main") | .id')

if [[ $# -gt 0 ]]; then
  extra_checks=$(printf '%s\n' "$@" | jq -R --argjson app "$GITHUB_ACTIONS_APP_ID" \
    '{context: ., integration_id: $app}' | jq -s .)
elif [[ -n $existing_id ]]; then
  extra_checks=$(gh api "repos/$ORG/$repo/rulesets/$existing_id" \
    --jq '[.rules[] | select(.type == "required_status_checks") | .parameters.required_status_checks[]]')
else
  extra_checks='[]'
fi

default_checks=$(printf '%s\n' "${DEFAULT_CHECKS[@]}" | jq -R --argjson app "$GITHUB_ACTIONS_APP_ID" \
  '{context: ., integration_id: $app}' | jq -s .)

checks=$(jq -n --argjson defaults "$default_checks" --argjson extra "$extra_checks" \
  '($defaults + $extra) | unique_by(.context)')

ruleset=$(jq -n --argjson checks "$checks" '{
  name: "main",
  target: "branch",
  enforcement: "active",
  conditions: { ref_name: { include: ["~DEFAULT_BRANCH"], exclude: [] } },
  bypass_actors: [{ actor_id: 5, actor_type: "RepositoryRole", bypass_mode: "always" }],
  rules: [
    { type: "deletion" },
    { type: "non_fast_forward" },
    { type: "pull_request", parameters: {
        allowed_merge_methods: ["squash"],
        required_approving_review_count: 0,
        required_review_thread_resolution: true,
        dismiss_stale_reviews_on_push: false,
        require_code_owner_review: false,
        require_last_push_approval: false,
        require_extra_approval_for_unattributed_changes: false
    } },
    { type: "required_status_checks", parameters: {
        strict_required_status_checks_policy: false,
        do_not_enforce_on_create: false,
        required_status_checks: $checks
    } }
  ]
}')

if [[ -n $existing_id ]]; then
  gh api -X PUT "repos/$ORG/$repo/rulesets/$existing_id" --input - --silent <<<"$ruleset"
  echo "$ORG/$repo: ruleset \"main\" updated"
else
  gh api -X POST "repos/$ORG/$repo/rulesets" --input - --silent <<<"$ruleset"
  echo "$ORG/$repo: ruleset \"main\" created"
fi

jq -r '.[] | "  required: \(.context)"' <<<"$checks"
