#!/bin/bash
# One-time GitHub bootstrap for the Claude Resources vault.
# Creates the repo, pushes main once, protects it, leaves you on a work branch.
set -euo pipefail

cd "$(dirname "$0")/.."
REPO_NAME="claude-resources"

if [ ! -d .git ]; then
  git init -b main
fi

git add -A
if ! git rev-parse HEAD >/dev/null 2>&1; then
  git commit -m "Claude Resources vault: Karpathy LLM Wiki pattern for Claude/AI content

Scaffold (CLAUDE.md schema, Index.md, log.md, .obsidian), tools/wiki CLI
(status/diff/apply/discard/lint/log with dry-run gate), three seed ingests
(Karpathy gist, Claude Code best practices, Building Effective Agents),
first lint report, README."
fi

if ! gh repo view "$REPO_NAME" >/dev/null 2>&1; then
  gh repo create "$REPO_NAME" --private --source . --push
else
  git remote get-url origin >/dev/null 2>&1 || \
    git remote add origin "$(gh repo view "$REPO_NAME" --json url -q .url).git"
  git push -u origin main
fi

# Protect main: PRs only from here on.
gh api -X PUT "repos/{owner}/$REPO_NAME/branches/main/protection" \
  --input - <<'JSON' >/dev/null
{
  "required_status_checks": null,
  "enforce_admins": false,
  "required_pull_request_reviews": { "required_approving_review_count": 0 },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
JSON
echo "main is now protected (no direct pushes, no force pushes)."

git checkout -b wiki/updates
echo "Done. You are on 'wiki/updates' — commit vault changes here and PR into main."
