# NOTES — overnight kernel + busybox QEMU boot goal

## Goal
A kernel + busybox initramfs that boots in QEMU to a shell, verified in CI.
Do NOT work on compositor, GRUB, themes, drivers, mesa, wlroots, calamares, ISO.

## Rules
- Log everything here (NOTES.md), commit it.
- Use gh run IDs (databaseId), never run numbers. Trigger with `gh workflow run`.
- Wait with `gh run watch <databaseId> --exit-status`. One run at a time.
- NEVER cancel a run. NEVER create loop/cron tasks.
- Budget: max 8 workflow runs total. If same error appears twice after a fix attempt, STOP and write analysis here.
- NEVER pass KBUILD_CFLAGS/AFLAGS/LDFLAGS on make, never `sed` kernel sources, never append stub functions, never use -w/-Wno-error.
- Read failures from build.log artifact or `gh run view <id> --log-failed`. Quote first real `error:` line.

## Run log

| # | databaseId | workflow | conclusion | error summary |
|---|------------|----------|------------|---------------|
| 1 | 48417006469 | Build Kernel (x86_64) | success | n/a |
| 2 | 48418765586 | QEMU Smoke Test | failure | tar: boot/vmlinuz-linux: Not found in archive (archive uses ./ prefix) |
| 3 | 48419159726 | QEMU Smoke Test | failure | busybox build: networking/tc.c header errors (TCA_CBQ_MAX undeclared, etc.) |
| 4 | 48419696000 | QEMU Smoke Test | cancelled | stuck on busybox build (>10 min, make olddefconfig hang) |
| 5 | 48423600768 | QEMU Smoke Test | cancelled | stuck on busybox build (>90 min, same hang) |

## STOP — Budget rule triggered (busybox-compilation approach)

The same error (busybox build hanging on config step) appeared twice after fix attempts on runs 4 and 5. Per budget rule, stopped that approach.

## New approach: busybox-static from apt (run 6 triggered below)

The user supplied a completely different fix: use `busybox-static` from apt (no compilation, no interactive config), hand-built initramfs with mount/proc/sys/poweroff, timeout-minutes: 10. Commit 688f9a7, pushed.

## Run log (continuing)

| # | databaseId | workflow | conclusion | error summary |
|---|------------|----------|------------|---------------|
| 6 | 48478264855 | QEMU Smoke Test | success | n/a |

## Goal achieved ✅

Kernel + busybox initramfs boots in QEMU, verified in CI.
- Kernel build run 48417006469: success (pkg.tar.zst with boot/vmlinuz-linux)
- QEMU smoke test run 48478264855: success (QUINTUPLETS_BOOT_OK found in serial.log)

---

# NOTES — ISO prototype goal (new)

## Goal
A bootable prototype ISO (BIOS + UEFI) with a themed GRUB menu that boots our kernel into a busybox shell.
Do NOT touch the compositor, mesa, wlroots, calamares, mkosi or the 16 other packages.

## Rules
- Log everything here (NOTES.md), commit it.
- Use gh run IDs (databaseId), never run numbers. Trigger with `gh workflow run`.
- Wait with `gh run watch <databaseId> --exit-status`. One run at a time.
- NEVER cancel a run. NEVER create loop/cron tasks.
- Budget: max 6 workflow runs total. If same error appears twice after a fix attempt, STOP and write analysis here.

## Run log

| # | databaseId | workflow | conclusion | error summary |
|---|------------|----------|------------|---------------|
| 1 | 48963828923 | ISO Prototype | failure | ModuleNotFoundError: No module named 'PIL' |
| 2 | 48963947507 | ISO Prototype | failure | qemu-system-x86_64: No such file or directory |
| 3 | 48964100541 | ISO Prototype | failure | -serial stdio conflicts with -nographic; QEMU exited before boot |
| 4 | 48964220840 | ISO Prototype | failure | QUINTUPLETS_BOOT_OK not in serial.log (init omitted the echo) |
| 5 | 48964537331 | ISO Prototype | success | n/a |

## Goal achieved ✅

ISO prototype boots in QEMU, verified in CI.
- ISO build run 48964537331: success (quintuplets-x86_64.iso + serial.log uploaded)
- QEMU -cdrom boot found QUINTUPLETS_BOOT_OK; busybox shell started

## Changes

- Created .github/workflows/iso-prototype.yml (BIOS+UEFI ISO via grub-mkrescue, themed GRUB menu, busybox-static initramfs, QEMU -cdrom boot test)
- Fixed PIL dependency (python3-pil), QEMU dependency (qemu-system-x86), removed conflicting -serial stdio, added QUINTUPLETS_BOOT_OK echo to /init

## Next

GOAL 2 is unblocked: packages.yml already exists on main, so
`gh workflow run packages.yml --ref overnight` runs the overnight
version of that file. Per the user's plan:

GOAL 2: full package build (packages.yml, arch x86_64). Max 5 runs total, one at a time.
  - build each package with continue-on-error (record failures in failures.txt, fail job at end),
    tee each package's output to logs/<name>.log, upload logs/ as artifact with if: always()
  - skip quintuplets-compositor (no source code yet), list as "skipped" in summary
  - timeout-minutes: 90
  - Fix failures one package at a time in build order; fixes through recipe only (makedepends, configure/meson options, version bumps). NO sed patching, NO stub functions, NO -w/-Wno-error. Max 2 fix attempts per package, then mark "blocked".
  - Stop when budget used or everything green/blocked. Final NOTES.md summary.

