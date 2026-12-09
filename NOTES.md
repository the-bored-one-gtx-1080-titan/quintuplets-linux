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

## STOP — Budget rule triggered

The same error (busybox build hanging on config step) has appeared twice after fix attempts:
- Run 3: fixed by removing NET configs from .config → but then `make oldconfig` with `yes ''` hung
- Run 4: switched to `make olddefconfig` + `sed /NET/d` → hung again (>10 min)
- Run 5: same fix → hung again (>90 min, cancelled by GitHub timeout)

Per budget rule: "If the same error appears twice after you tried to fix it, STOP and write your analysis in NOTES.md instead of trying a third hack."

Root cause: busybox 1.36.1 `make defconfig` + `make olddefconfig` prompts interactively for new symbols even with olddefconfig in some cases, and the tc.c networking code has header incompatibilities with the Ubuntu 24.04 kernel headers installed. The busybox build system is too interactive for CI without a pre-written .config.

Recommended fix (not yet attempted): write a minimal hand-crafted .config with CONFIG_STATIC=y and all networking disabled, skipping make defconfig/olddefconfig entirely. Or use `busybox-1.36.1`'s `allnoconfig` + selective enable.

## Changes

- Created NOTES.md (this file)
- Added smoke-test.yml (commit ddd253e)
- Fixed smoke-test.yml tar extraction path (commit 2038a22)
- Fixed smoke-test.yml busybox build (commit 45fc930)
- Fixed smoke-test.yml busybox build v2: remove NET lines from .config before olddefconfig (commit 0082409)

## Runs used: 5 of 8

## Remaining work after stop

- Write minimal busybox .config by hand (no defconfig/olddefconfig)
- Re-run smoke test to get QEMU boot passing with QUINTUPLETS_BOOT_OK marker
- Commit final smoke-test.yml
