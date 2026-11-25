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

## Contributing

1. Fork the repo
2. Create a feature branch
3. Add or update a package `recipe.yml`
4. Test locally with `ci/build-package.sh`
5. Open a pull request
