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

## Changes

- Created NOTES.md (this file)

## Next
Step 2: Create smoke-test.yml — build static busybox into initramfs with /init printing "QUINTUPLETS_BOOT_OK", boot in QEMU, check for marker, upload serial output artifact.
