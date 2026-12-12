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

---

# GOAL 2 — Full package build (FINAL)

## Status
GOAL 2 STOPPED — no further CI runs triggered.

Stop conditions met:
- Budget exhausted: run 12 (databaseId 48998678325) and run 13 (databaseId 49001349180) were the 2 budgeted runs counted from run 11.
- Stop rule: foot's `fcft_set_scaling_filter is deprecated [-Werror=deprecated-declarations]` error appeared identically in both run 12 and run 13 → same error appeared twice → STOP.

Branch `overnight` (never pushed to main; last commit pushed to origin/overnight):
- 5862977 goal2: fix seatd/systemd headers; mesa options; sysroot header assertion
- 7b73805 goal2: fix mesa gallium-drivers softpipe -> swrast (committed + pushed, NOT CI-triggered)

Full commit list on `overnight` (not pushed beyond overnight; run 12 ran stale code from commit 14a3387):
- 439ea25 Fix run 5 failures: sysroot headers, base pkg exemption, busybox mirror
- b617b74 Fix: remove valgrind-dev (not available on Ubuntu 24.04)
- 676eb47 Run 8 root-cause fixes: sysroot include dir, PKG_CONFIG_PATH re-apply, libdrm valgrind, mesa opengl
- a5a0cea Run 10 fixes: add fontconfig-dev and glslang-tools, copy multiarch includes into sysroot
- 77a5f39 Run 10 fixes: add libclc-15-dev and libglib2.0-dev to apt line
- 14a3387 Run 12 fixes: -isystem for sysroot headers, restore host header copy, disable PKG_CONFIG_SYSROOT_DIR
- 5862977 Run 12/13 fixes: remove host header copy; remove PKG_CONFIG_SYSROOT_DIR; -isystem; rewrite .pc prefix to $SYSROOT/usr; fast-fail assertion; libsystemd-dev apt dep; mesa -Dgallium-drivers=softpipe (invalid — see below)
- 7b73805 mesa gallium-drivers softpipe -> swrast (softpipe not a valid meson choice; swrast is the software rasterizer)

## Run 12 results (databaseId 48998678325, failure)
Built OK: mesa, libdrm, libxkbcommon, pixman, wayland, wayland-protocols, glibc, linux, linux-headers, busybox, systemd.

Failures:
- **seatd**: `systemd/sd-bus.h: No such file or directory` — systemd built OK but seatd couldn't find `systemd/sd-bus.h`. Root cause: `libsystemd-dev` not in apt makedepends, so host lacks the header. FIXED by adding `libsystemd-dev` to apt line (verified in run 13).
- **foot**: `fcft_set_scaling_filter is deprecated [-Werror=deprecated-declarations]` at main.c:518 — fcft subproject header marks function deprecated; foot builds with -pedantic -Werror. Not fixable within allowed rules (no sed sources, no -Wno-error).
- **wlroots**: empty package — cascade from mesa/seatd.
- **netsurf**: build failed exit 2 — pre-existing blocked.

## Run 13 results (databaseId 49001349180, failure)
Built OK: seatd, systemd (libsystemd-dev fix works — both now build), glibc, linux, linux-headers, busybox, pixman, wayland, wayland-protocols, libxkbcommon, libinput.

Failures:
- **mesa**: empty package (size=91, files=0) — NEW regression introduced by my commit 5862977: `-Dgallium-drivers=softpipe` is NOT a valid meson gallium-driver choice. meson setup errors: `Options "softpipe" are not in allowed choices`. The software rasterizer option is `swrast`. FIXED in commit 7b73805 (softpipe → swrast), NOT CI-triggered.
- **foot**: same `fcft_set_scaling_filter is deprecated` error as run 12 → stop rule triggered.
- **wlroots**: empty package — cascade from mesa failure.
- **netsurf**: build failed exit 2 — pre-existing blocked.

## Run results table (final, run 13 disposition)

| Package | Size | Regular files | First real error | Disposition |
|---------|------|---------------|------------------|-------------|
| glibc | — | many (base) | — | built (base, sysroot-exempt) |
| linux | — | few (base) | — | built (base, sysroot-exempt) |
| linux-headers | — | many (base) | — | built (base, sysroot-exempt) |
| busybox | — | many (base) | — | built (base, sysroot-exempt) |
| pixman | — | many | — | built |
| wayland | — | many | — | built |
| wayland-protocols | — | many | — | built |
| libxkbcommon | — | many | — | built |
| libdrm | — | many | `fatal error: valgrind.h: No such file or directory` | FIXED (`-Dvalgrind=disabled`) |
| systemd | — | — | — | built (run 13, after libsystemd-dev added) |
| seatd | — | — | — | built (run 13, after libsystemd-dev added) |
| libinput | — | many | — | built (run 13) |
| mesa | 91B | 0 | meson: `Options "softpipe" are not in allowed choices` | FIXED in code (swrast) but NOT CI-triggered — stop rule + budget exhausted |
| foot | — | 0 | `fcft_set_scaling_filter is deprecated [-Werror=deprecated-declarations]` | BLOCKED — same error in run 12 and run 13; not fixable within allowed rules |
| wlroots | 91B | 0 | `empty package` (cascade from mesa) | BLOCKED (cascade: depends on mesa/seatd) |
| netsurf | — | 0 | build failed exit 2 | BLOCKED (pre-existing; nsgenbind issues; complex build system) |
| quintuplets-compositor | — | — | skipped (no source code yet) | skipped |

## Root causes fixed
- **libdrm valgrind.h**: `-Dvalgrind=disabled` → libdrm builds.
- **sysroot -I vs -isystem**: sysroot headers compiled with `-I` + `-pedantic -Werror` turned GNU extensions (`__int128`, `_Float32`) into hard errors for seatd/foot. Fixed by `-isystem` instead of `-I`.
- **host header copy / PKG_CONFIG_SYSROOT_DIR**: removed host header copy into sysroot and removed `PKG_CONFIG_SYSROOT_DIR`; pkg-config now finds system libs directly on host `/usr` paths. Fixed libxkbcommon `libxml/parser.h not found`.
- **mesa libclc**: `-Dvulkan-drivers=` (empty) + `-Dllvm=disabled` → libclc no longer required; mesa passes meson setup.
- **seatd/systemd sd-bus.h**: added `libsystemd-dev` to apt makedepends → both build (run 13).
- **.pc prefix rewrite**: `prefix=/usr` → `prefix=$SYSROOT/usr` so pkg-config finds built packages in sysroot.
- **Fast-fail assertion**: `find $SYSROOT -name limits.h -o -name stdlib.h -o -path '*/linux/types.h'` must print nothing else job fails.

## Root causes remaining (blocked)
- **foot**: `fcft_set_scaling_filter` deprecated in fcft header; foot uses -pedantic -Werror. Not fixable within allowed rules (no sed sources, no -Wno-error, no disabling core features). Same error appeared twice (runs 12 & 13) → STOP.
- **netsurf**: complex build system (nsgenbind), pre-existing block. Not fixable within allowed rules.

## Cascades (not fixed directly, per triage rules)
- **wlroots** depends on mesa and seatd → empty package when mesa fails.
- (libinput now builds since systemd builds.)

## Hardware acceleration note
Mesa is built with `-Dgallium-drivers=swrast -Dvulkan-drivers= -Dglx=disabled -Dllvm=disabled -Dgbm=enabled -Dplatforms=wayland`, so only software rendering (swrast) is available. Hardware acceleration (iris/radeonsi/vulkan drivers) requires LLVM + libclc, which is out of scope for this build — add LLVM/libclc to apt and re-enable those drivers in a future run if GPU acceleration is needed.

Note: commit 7b73805 (mesa softpipe→swrast) is committed and pushed to origin/overnight but was NOT CI-triggered because the stop rule and budget were exhausted. It should be verified in a future run if budget is restored.

## GOAL 1 status (already complete)
ISO prototype: built and verified in CI.
- Kernel build run 48417006469: success (pkg.tar.zst with boot/vmlinuz-linux)
- QEMU smoke test run 48478264855: success (QUINTUPLETS_BOOT_OK found in serial.log)
- ISO build run 48964537331: success (quintuplets-x86_64.iso + serial.log uploaded; QEMU -cdrom boot found QUINTUPLETS_BOOT_OK; busybox shell started)

