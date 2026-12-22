#!/usr/bin/env bash
# Runs against a throwaway HOME with fake tools; touches nothing real.
set -u
root="$(cd "$(dirname "$0")/.." && pwd)"
s="$root/skills/disk-doctor/scripts"
tmp="$(mktemp -d)"
mkdir -p "$tmp/home/.npm" "$tmp/bin" "$tmp/my projects/app/node_modules"
dd if=/dev/zero of="$tmp/my projects/app/node_modules/blob" bs=1024 count=64 2>/dev/null
for t in npm pnpm yarn brew pod xcrun; do
  printf '#!/bin/sh\necho "%s $*" >> "%s/calls"\n' "$t" "$tmp" > "$tmp/bin/$t"; chmod +x "$tmp/bin/$t"
done
pass=0; fail=0
check() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }
env_run() { HOME="$tmp/home" PATH="$tmp/bin:/usr/bin:/bin" "$@"; }

out="$(env_run bash "$s/clean.sh")"
check "preview calls nothing" '[ ! -f "$tmp/calls" ]'
check "preview says so" 'echo "$out" | grep -q "Preview only"'
env_run bash "$s/clean.sh" --apply >/dev/null
check "apply calls npm" 'grep -q "npm cache clean" "$tmp/calls"'
check "apply never deletes a simulator by id" '! grep -E "simctl delete [0-9A-F-]{36}" "$tmp/calls"'
out="$(env_run env DISK_DOCTOR_MIN_KB=1 bash "$s/scan.sh" --projects "$tmp/my projects")"
check "scan finds node_modules" 'echo "$out" | grep -q "app/node_modules"'
check "scan quotes spaces" 'echo "$out" | grep -qF "my\\ projects"'
check "scan deletes nothing" '[ -f "$tmp/my projects/app/node_modules/blob" ]'
env_run bash "$s/scan.sh" --projects /nonexistent >/dev/null 2>&1
check "bad dir exits 2" '[ $? -eq 2 ]'
env_run bash "$s/clean.sh" --bogus >/dev/null 2>&1
check "bad flag exits 2" '[ $? -eq 2 ]'
check "no rm in clean.sh" '! grep -vE "^#" "$s/clean.sh" | grep -qE "(^|[ ;&|])rm "'
echo "pass=$pass fail=$fail (temp dir: $tmp)"
[ "$fail" -eq 0 ]
