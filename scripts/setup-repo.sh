#!/usr/bin/env bash
# Configure baseline repository settings.
# Usage: bash scripts/setup-repo.sh [owner/repository]
set -Eeuo pipefail

if ! command -v gh >/dev/null 2>&1; then
  echo "ERROR: GitHub CLI (gh) is required." >&2
  exit 1
fi

REPO="${1:-$(gh repo view --json nameWithOwner --jq .nameWithOwner)}"
if [[ ! "$REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
  echo "ERROR: expected repository in owner/name format, got: $REPO" >&2
  exit 1
fi

echo "Configuring repository: $REPO"
echo "Checking GitHub CLI authentication..."
gh auth status

echo "Creating/updating labels..."
declare -A LABELS=(
  ["bug"]="d73a4a"
  ["enhancement"]="a2eeef"
  ["dependencies"]="0075ca"
  ["documentation"]="0075ca"
  ["security"]="ee0701"
  ["automated"]="7057ff"
  ["stale"]="ededed"
  ["size/XS"]="3cbf00"
  ["size/S"]="5d9801"
  ["size/M"]="7f6f00"
  ["size/L"]="b45309"
  ["size/XL"]="b91c1c"
)

for label in "${!LABELS[@]}"; do
  color="${LABELS[$label]}"
  if ! gh label create "$label" --color "$color" --repo "$REPO" 2>/dev/null; then
    gh label edit "$label" --color "$color" --repo "$REPO"
  fi
done

echo "Creating GitHub environments..."
for environment in testpypi pypi github-pages; do
  gh api "repos/$REPO/environments/$environment" --method PUT >/dev/null
done

cat <<'EOF'

Repository variables and secrets
--------------------------------
Create this repository VARIABLE manually:
  ENABLE_GITHUB_ACTIONS=true

The workflows are disabled when this variable is unset or false.
Optional secret:
  SLACK_WEBHOOK_URL

For PyPI/TestPyPI, configure Trusted Publishing and matching GitHub
environments. Do not store long-lived PyPI tokens in repository secrets.

Branch protection is intentionally not changed automatically. Configure
required pull-request reviews and the current required check
"Validate workflow templates" after confirming the workflow is enabled.

EOF

echo "Setup completed for $REPO"
echo "Settings: https://github.com/$REPO/settings"
