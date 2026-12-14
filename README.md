# Quintuplets Linux

A source-based Linux distribution for x86_64 and aarch64, built with glibc, systemd, and Wayland, featuring a custom wlroots-based compositor.

## Overview

Quintuplets Linux is a source-based distro where every package is built from source using recipe-driven CI. Target architectures are x86_64 (PC) and aarch64 (Raspberry Pi 4 / BCM2711). The base system uses glibc + systemd + Wayland, with a custom wlroots compositor (`quintuplets-compositor`) and terminal (`foot`).

## Repository Layout

```
quintuplets-linux/
├── .github/workflows/packages.yml   # CI: builds all packages from ci/build-order.txt
├── ci/
│   ├── build-order.txt              # Ordered list of packages to build
│   ├── common.sh                    # Shared build functions (cross env, source fetch)
│   ├── build-package.sh             # Local single-package build helper
│   ├── discover_packages.py         # Discovers packages from build order
│   └── generate_repo_index.py       # Generates package repository index
├── packages/
│   ├── core/                        # Core system packages
│   │   ├── kernel/                  # Linux kernel 6.10.5 (x86_64 + aarch64)
│   │   ├── glibc/
│   │   ├── systemd/
│   │   ├── busybox/
│   │   ├── libdrm/
│   │   ├── libxkbcommon/
│   │   ├── pixman/
│   │   ├── libinput/
│   │   └── ...
│   ├── wayland/                     # Wayland stack
│   │   ├── wayland-protocols/
│   │   ├── wayland/
│   │   ├── seatd/
│   │   ├── mesa/
│   │   └── wlroots/
│   ├── desktop/                     # Desktop environment
│   │   ├── quintuplets-compositor/  # Custom wlroots compositor
│   │   └── foot/                    # Wayland terminal emulator
│   └── */recipe.yml                 # Build recipe for each package
└── README.md
```

Each package directory contains a `recipe.yml` with:

```yaml
name: package-name
version: 1.0.0
arch:
  - x86_64
  - aarch64
depends:
  - dependency1
makedepends:
  - build-dependency1
source:
  url: https://example.com/source.tar.xz
  sha256: deadbeef...
build: |
  #!/usr/bin/env bash
  ./configure --prefix=/usr
  make -j$(nproc)
  make DESTDIR=$PKGDIR install
```

## CI / Build System

GitHub Actions runs `.github/workflows/packages.yml` on push and `workflow_dispatch`. It:

1. Reads `ci/build-order.txt` for the ordered package list
2. Filters by architecture (x86_64 / aarch64)
3. Sources `ci/common.sh` for `setup_cross_env()` (sets `ARCH`, `CROSS_COMPILE`, `CC`, etc.)
4. Evaluates each package's `recipe.yml` build script
5. Uploads built packages as `.pkg.tar.zst` artifacts

### Build locally

```bash
# Build a single package
./ci/build-package.sh packages/core/kernel

# Or build all packages in order
source ci/common.sh
while IFS='|' read -r pkg path arch; do
  setup_cross_env "$arch"
  # ... run recipe build ...
done < ci/build-order.txt
```

## Supported Architectures

| Arch | Target | Notes |
|------|--------|-------|
| x86_64 | Generic PC | Native build on Ubuntu runner |
| aarch64 | Raspberry Pi 4 (BCM2711) | Cross-compiled |

## Packages

Built in dependency order from `ci/build-order.txt`:

- **Core**: glibc, linux-headers, linux (kernel 6.10.5), systemd, busybox, libdrm, libxkbcommon, pixman, libinput, netsurf
- **Wayland**: wayland-protocols, wayland, seatd, mesa, wlroots
- **Desktop**: foot (terminal), quintuplets-compositor

## License

MIT License — see [LICENSE](LICENSE) for details.

## Testing the live ISO

### VirtualBox (VMSVGA, 128 MB VRAM)

1. Export the built ISO artifact (`quintuplets-wayland-x86_64.iso`) from the
   `ISO Wayland Prototype` CI run.
2. Create a new VirtualBox VM:
   - Type: Linux, Version: Linux 2.6 / 3.x / 4.x / 5.x (64-bit)
   - Base Memory: 1024 MB or more
   - Processor: **1 or 2 CPUs** (VirtualBox defaults to KVM paravirtualization; if the VM hangs after the kernel entry line, set System → Processor to 1–2 CPUs and Paravirtualization to **None**)
   - Display → Graphics Controller: **VMSVGA**
   - Display → Video Memory: **128 MB**
   - Enable EFI (special OSes → Enable EFI) for UEFI boot, or leave off for BIOS
3. Attach the ISO to the virtual optical drive and boot.
4. The GRUB menu offers one entry per theme (ichika, nino, miku, yotsuba,
   itsuki) plus a debug/serial entry. Each entry passes `qt.theme=<name>` on
   the kernel command line; the compositor logs `theme: <name>` to the serial
   console.
5. The compositor starts `foot` automatically. Log in and use the terminal.

### Ventoy (Secure Boot off)

1. Copy `quintuplets-wayland-x86_64.iso` to a Ventoy-formatted USB drive.
2. Boot the target machine from the Ventoy drive and select the ISO.
3. **Disable Secure Boot** in the firmware before booting (the ISO is not
   signed with a Secure Boot key).
4. Choose a theme entry from the GRUB menu. The compositor logs
   `theme: <name>` to the serial console and paints the themed background.

### Known limits

- **Compositor**: `quintuplets-compositor` is a tinywl-derived wlroots
  compositor. It supports xdg-shell toplevels, move/resize, focus cycling
  (Alt+F1), theme cycling (Alt+T), and shutdown (Alt+Escape). It does not
  support XWayland, layer-shell, or input methods.
- **Themes**: Five hardcoded themes (ichika, nino, miku, yotsuba, itsuki)
  drawn with `wlr_scene_rect` backgrounds and 2px borders. Theme JSON files
  are installed to `/usr/share/quintuplets/themes/` for reference; the active
  theme is selected via `qt.theme=<name>` on the kernel cmdline (default:
  ichika) and can be cycled at runtime with Alt+T.
- **Graphics**: Relies on a DRM driver binding `/dev/dri/card0` (virtio_gpu,
  bochs-drm, vmwgfx on VirtualBox, or simpledrm/simplefb fallback). The
  kernel enables `CONFIG_DRM_VIRTIO_GPU`, `CONFIG_DRM_BOCHS`,
  `CONFIG_DRM_VMWGFX`, `CONFIG_DRM_SIMPLEDRM`, `CONFIG_SYSFB`,
  `CONFIG_SYSFB_SIMPLEFB`, `CONFIG_FB`, `CONFIG_FRAMEBUFFER_CONSOLE`.
  `WLR_RENDERER=pixman` is used because CI/QEMU guests lack a DRI/EGL driver.
- **Input**: Keyboard and pointer via libinput/seatd. Touchpad and other
  input devices depend on the target hardware's drivers.
- **Real hardware**: The Lenovo IdeaPad 3 15ADA05 (AMD Ryzen/Vega) is the
  first real-hardware target; needed drivers/firmware (amdgpu, rtw88 Wi-Fi,
  snd-hda-intel/snd-sof-amd-acp audio, rtl8169 ethernet) are unverified
  until `lspci -nnk` is read from that laptop.

## Contributing

1. Fork the repo
2. Create a feature branch
3. Add or update a package `recipe.yml`
4. Test locally with `ci/build-package.sh`
5. Open a pull request
