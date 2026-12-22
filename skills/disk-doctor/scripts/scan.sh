#!/usr/bin/env bash
# Read-only disk report. Deletes nothing. Works with macOS bash 3.2 and Linux.
# Usage: scan.sh [--projects DIR]
set -u
projects=""
while [ $# -gt 0 ]; do
  case "$1" in
    --projects) [ $# -ge 2 ] || { echo "--projects needs a directory" >&2; exit 2; }; projects="$2"; shift 2 ;;
    -h|--help) echo "Usage: scan.sh [--projects DIR]"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done
[ -z "$projects" ] || [ -d "$projects" ] || { echo "Not a directory: $projects" >&2; exit 2; }

os="$(uname -s)"
vol="$HOME"
[ "$os" = "Darwin" ] && [ -d /System/Volumes/Data ] && vol=/System/Volumes/Data

echo "== Free space"
df -h "$vol"

size_kb() { du -sk "$1" 2>/dev/null | awk 'NR==1{print $1}'; }
human() { awk -v k="$1" 'BEGIN{ if (k>=1048576) printf "%.1f GB", k/1048576; else printf "%.0f MB", k/1024 }'; }

# row PATH "what is lost"  -> printed only when 100 MB or more
rows=""
row() {
  [ -d "$1" ] || return 0
  kb="$(size_kb "$1")"
  [ -n "$kb" ] && [ "$kb" -ge "${DISK_DOCTOR_MIN_KB:-102400}" ] || return 0
  rows="${rows}${kb}	$1	$2
"
}

row "$HOME/.npm" "npm cache (re-downloaded)"
row "$HOME/.cache" "tool caches (re-downloaded)"
row "$HOME/.gradle/caches" "Gradle cache (slow first build)"
if [ "$os" = "Darwin" ]; then
  L="$HOME/Library"
  row "$L/Developer/Xcode/DerivedData" "build output (slow first build)"
  row "$L/Developer/Xcode/iOS DeviceSupport" "device symbols (re-copied when a device connects)"
  row "$L/Developer/CoreSimulator/Devices" "simulators and the app data inside them"
  row "$L/Caches/CocoaPods" "pod cache (re-downloaded)"
  row "$L/Caches/Homebrew" "Homebrew downloads"
fi

if [ -n "$projects" ]; then
  while IFS= read -r d; do
    [ -n "$d" ] && row "$d" "project dependency/build folder (reinstall needed)"
  done <<LIST
$(find "$projects" -type d \( -name node_modules -o -name Pods -o -name .next -o -name DerivedData \) -prune -print 2>/dev/null)
LIST
fi

echo
echo "== Largest reclaimable folders (100 MB and up)"
sorted="$(printf '%s' "$rows" | sort -rn)"
if [ -z "$sorted" ]; then
  echo "none"
else
  printf '%s\n' "$sorted" | while IFS="	" read -r kb path lost; do
    printf '%-10s %s  [%s]\n' "$(human "$kb")" "$path" "$lost"
  done
fi

echo
echo "== Active processes (do not clean under these)"
active="$(ps -axo pid=,command= 2>/dev/null | grep -E 'xcodebuild|expo start|next dev|vite|metro|gradle' | grep -vE 'grep|scan\.sh' | cut -c1-120)"
[ -n "$active" ] && echo "$active" || echo "none detected"
if command -v xcrun >/dev/null 2>&1; then
  booted="$(xcrun simctl list devices booted 2>/dev/null | grep Booted)"
  [ -n "$booted" ] && { echo "Booted simulators:"; echo "$booted"; }
fi

echo
echo "== Needs your decision (nothing below is run by this tool)"
if [ -n "$sorted" ]; then
  printf '%s\n' "$sorted" | while IFS="	" read -r kb path lost; do
    case "$path" in
      */CoreSimulator/Devices) echo "# $(human "$kb"): list with 'xcrun simctl list devices', then 'xcrun simctl delete <UDID>'" ;;
      */.npm|*/.cache|*/Caches/Homebrew|*/Caches/CocoaPods) : ;;
      *) printf '# %s, lost: %s\nrm -rf %q\n' "$(human "$kb")" "$lost" "$path" ;;
    esac
  done
fi
