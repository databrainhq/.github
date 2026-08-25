#!/usr/bin/env bash
# Creates the PRD labels and installs the gate caller workflow in the target repos.
#
#   ./setup/install-prd-gate.sh --dry-run          # show what would happen
#   ./setup/install-prd-gate.sh                    # create labels
#   ./setup/install-prd-gate.sh --with-workflow    # labels + open a PR adding the caller
#
# Needs: gh CLI, authenticated with repo admin on databrainhq.
# This script never force-pushes and never deletes anything.

set -euo pipefail

REPOS=(frontend-mono backend plugin-in-app)
ORG=databrainhq
DRY=0
WITH_WORKFLOW=0

for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    --with-workflow) WITH_WORKFLOW=1 ;;
    *) echo "unknown flag: $a" >&2; exit 2 ;;
  esac
done

run() { if [ "$DRY" = 1 ]; then echo "DRY: $*"; else "$@"; fi; }

# name|color|description
LABELS=(
  "PRD|0E8A16|This issue is a PRD. Required before a PR can merge."
  "prd:draft|FBCA04|PRD is being written. Not ready for review."
  "prd:lite|C5DEF5|One-page PRD. Fix, hotfix RCA, or small feature."
  "prd-approved|0052CC|PRD approved. PRs may now reference this issue and merge."
  "prd-exempt|5319E7|This PR skips the PRD gate. Applied by a maintainer, with a reason in the PR."
)

for repo in "${REPOS[@]}"; do
  echo "== $ORG/$repo =="
  for spec in "${LABELS[@]}"; do
    IFS='|' read -r name color desc <<< "$spec"
    # --force updates colour/description if the label already exists; it never deletes.
    run gh label create "$name" --repo "$ORG/$repo" --color "$color" --description "$desc" --force
  done

  if [ "$WITH_WORKFLOW" = 1 ]; then
    tmp="$(mktemp -d)"
    run gh repo clone "$ORG/$repo" "$tmp/$repo" -- --depth=1
    if [ "$DRY" = 0 ]; then
      mkdir -p "$tmp/$repo/.github/workflows"
      cp "$(dirname "$0")/caller-workflow.yml" "$tmp/$repo/.github/workflows/prd-gate.yml"
      git -C "$tmp/$repo" checkout -b chore/prd-gate
      git -C "$tmp/$repo" add .github/workflows/prd-gate.yml
      git -C "$tmp/$repo" commit -m "ci: require an approved PRD before a PR can merge"
      git -C "$tmp/$repo" push -u origin chore/prd-gate
      gh pr create --repo "$ORG/$repo" --base main --head chore/prd-gate \
        --title "ci: PRD gate" \
        --body "Adds the shared PRD gate. See databrainhq/.github/docs/PRD-POLICY.md.

Not enforcing until someone makes \`PRD gate / prd\` a required status check on \`main\`."
    fi
  fi
done

echo
echo "Labels done. Remaining manual steps (cannot be scripted safely):"
echo "  1. databrainhq/.github -> Settings -> Actions -> General -> Access -> allow org repos."
echo "  2. Add org secret PRD_GATE_TOKEN (read access to Issues)."
echo "  3. Make 'PRD gate / prd' a required status check on each repo's default branch."
