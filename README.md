# devdisk-doctor 🩺

**"Your disk is almost full." Again.** Simulators, DerivedData, CocoaPods, npm: iOS and JavaScript builds eat gigabytes and never give them back.

devdisk-doctor is a Claude Code plugin (and two plain Bash scripts) that finds where the space went and frees it **without destroying anything you can't get back**.

## Why it is different

- **It never runs `rm`.** Only official cache cleaners run, and only with `--apply`. Everything else is printed for you to decide.
- **Read-only first.** `scan.sh` changes nothing.
- **It looks for running work.** Builds, dev servers and booted simulators are listed before you clean under them.
- **It tells you what you lose** next to each command.

## Install (Claude Code)

```
/plugin marketplace add ferhatatagun/devdisk-doctor
/plugin install devdisk-doctor@devdisk-doctor
```

Then say: *"my disk is full"*.

## Use without any AI

```bash
git clone https://github.com/ferhatatagun/devdisk-doctor && cd devdisk-doctor
bash skills/disk-doctor/scripts/scan.sh                     # report
bash skills/disk-doctor/scripts/scan.sh --projects ~/code   # also node_modules, Pods, .next
bash skills/disk-doctor/scripts/clean.sh                    # preview
bash skills/disk-doctor/scripts/clean.sh --apply            # run official cleaners
```

`--apply` empties package manager caches and deletes simulators Xcode marks unavailable. Caches are downloaded again when needed, so have a network connection for the next install.

## Support

| OS | Status |
|---|---|
| macOS | Tested |
| Linux | Scripts written for it, **not tested yet** |
| Windows | Scripts do not run; the skill asks the AI to apply the same rules in PowerShell, **untested** |

Tests: `bash tests/test.sh` (uses a throwaway HOME and fake tools).

## Türkçe

Disk yine mi doldu? devdisk-doctor yeri neyin kapladığını bulur, yalnızca araçların kendi önbellek temizleyicilerini çalıştırır, geri kalan her şeyi ne kaybedeceğinizi yazarak size bırakır. `rm` çalıştırmaz. Kurulum komutları yukarıda; sonrasında Claude'a "diskim doldu" demeniz yeterli.

Issues and pull requests are welcome, especially Linux and Windows reports.

MIT License.
