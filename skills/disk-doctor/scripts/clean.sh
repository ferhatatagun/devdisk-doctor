#!/usr/bin/env bash
# Runs official cache cleaners only. Never calls rm. Preview by default.
# Usage: clean.sh [--apply]
set -u
apply=0
case "${1:-}" in
  "") ;;
  --apply) apply=1 ;;
  -h|--help) echo "Usage: clean.sh [--apply]"; exit 0 ;;
  *) echo "Unknown option: $1" >&2; exit 2 ;;
esac

failed=0
run() {
  command -v "$1" >/dev/null 2>&1 || return 0
  if [ "$apply" -eq 0 ]; then echo "would run: $*"; return 0; fi
  echo "running: $*"
  "$@" >/dev/null 2>&1 || { echo "  failed (skipped): $*"; failed=$((failed+1)); }
}

cd "$HOME" || exit 1   # keep project-level package manager settings out of the way
run npm cache clean --force
run pnpm store prune
run yarn cache clean
run brew cleanup --prune=all -s
run pod cache clean --all
[ "$(uname -s)" = "Darwin" ] && run xcrun simctl delete unavailable

[ "$apply" -eq 0 ] && echo "Preview only. Re-run with --apply."
echo "Done. Failed: $failed"
