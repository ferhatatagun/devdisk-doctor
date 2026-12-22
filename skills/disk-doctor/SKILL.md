---
name: disk-doctor
description: Diagnose and safely free disk space on a developer machine (Xcode DerivedData, iOS simulators, CocoaPods, npm/pnpm/Homebrew caches, node_modules). Use when the user reports low disk space, "disk full", "no space left on device", a macOS low-storage popup, or builds failing for lack of space.
---

# Disk Doctor

Free space without destroying anything the user cannot get back.

## Rules
1. Measure before touching anything. Report free space before and after.
2. Only `clean.sh --apply` (official cache cleaners) runs without a further question.
3. Everything else: show the command with its size and what is lost, and let the user decide. Never run a removal the user has not approved.
4. If a hook, permission rule or safety check blocks a removal, hand the command to the user. Do not rephrase, split or script around it.
5. Never suggest removing Xcode Archives (they hold the dSYMs needed to read crash reports), documents, photos, keychains, or a repository with uncommitted work.

## Workflow
1. `bash scripts/scan.sh` (read-only). Add `--projects <dir>` only for a folder the user named; large trees are slow.
2. Check the "Active processes" section. Running builds, dev servers or booted simulators may belong to another session: do not clean under them, say so and wait.
3. `bash scripts/clean.sh` to preview, `bash scripts/clean.sh --apply` to run.
4. Re-measure. If still low, present the "Needs your decision" items, largest first, one code block each.
5. Verify after the user says they ran them.

## Reading the numbers
- On macOS judge by `df` on `/System/Volumes/Data`, not `/`.
- APFS clones make `du` over-count (browser code-signing clones under `/private/var/folders` can report hundreds of GB that are not real).
- zsh asks `[yn]` for `rm dir/*`; a non-interactive shell stalls. Remove the directory itself.
- Space that vanishes again usually means something is still writing: a booted simulator, a watcher, a looping build.

## Stop it coming back
Offer, do not impose: reuse one `-derivedDataPath` per project, reuse simulators instead of creating one per screenshot run, `xcrun simctl shutdown all` at the end of build scripts, and a free-space check that aborts a build below a threshold.

## Other operating systems
`scan.sh` covers macOS and Linux. On Windows these scripts are untested and unsupported: apply the same rules with PowerShell (`Get-PSDrive`, `Get-ChildItem`), measure first, use each tool's official cache command, and ask before any removal.
