#!/usr/bin/env bash
# ==============================================================================
# sync-dotfiles.sh — Safely commit and push sway-dotfiles changes to GitHub
# ==============================================================================
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NO_PUSH=0

for arg in "$@"; do
    case "$arg" in
        --no-push) NO_PUSH=1 ;;
        -h|--help)
            echo "Usage: $(basename "$0") [--no-push]"
            echo "Commits modified/untracked files in $REPO_DIR and pushes to origin."
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 1
            ;;
    esac
done

cd "$REPO_DIR"

if ! git rev-parse --is-inside-work-tree &>/dev/null; then
    echo "Error: $REPO_DIR is not a git repository." >&2
    exit 1
fi

# Exit cleanly if working tree is clean
if [[ -z "$(git status --porcelain)" ]]; then
    exit 0
fi

# Stage changes in tracked config directories and repo root
git add -A .config/ scripts/ systemd/ install.sh README.md .gitignore 2>/dev/null || git add -A

if git diff --cached --quiet; then
    exit 0
fi

CHANGED_FILES="$(git diff --cached --name-only | head -n 5 | paste -sd ', ' -)"
TOTAL_CHANGED="$(git diff --cached --name-only | wc -l | tr -d ' ')"
if [[ "$TOTAL_CHANGED" -gt 5 ]]; then
    COMMIT_MSG="chore(dotfiles): update ${CHANGED_FILES} (+$((TOTAL_CHANGED - 5)) more)"
else
    COMMIT_MSG="chore(dotfiles): update ${CHANGED_FILES}"
fi

git commit -m "$COMMIT_MSG"

if [[ "$NO_PUSH" -eq 0 ]] && git remote get-url origin &>/dev/null; then
    BRANCH="$(git symbolic-ref --short HEAD 2>/dev/null || echo main)"
    git push origin "$BRANCH"
fi
