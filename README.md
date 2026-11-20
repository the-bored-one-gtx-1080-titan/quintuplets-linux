# Quintuplets Linux

A minimal, dual-architecture (x86_64 + ARM64), source-based Linux distribution themed after *The Quintessential Quintuplets*.

## Philosophy

- **~350 MB installed** — compact daily driver
- **glibc + systemd + Wayland** — modern Linux stack
- **Custom wlroots compositor** — built from scratch with 5-sister theming
- **Source-based package manager** — every package built from source
- **Cross-compiled** — build on x86_64, run on both architectures
- **CI-first** — GitHub Actions does the heavy lifting

## Architecture

```
quintuplets-linux/
├── .github/workflows/     # CI pipelines
├── ci/                    # Local build scripts
├── toolchain/             # Cross-compilation toolchain configs
├── kernel/                # Kernel configs (x86_64 + Pi 4)
├── initramfs/             # Initramfs generator
├── pkgmgr/                # Custom package manager (WIP)
├── packages/              # Package recipes
│   ├── core/              # Base system (glibc, systemd, kernel, etc.)
│   ├── wayland/           # Wayland stack (wlroots, mesa, etc.)
│   ├── desktop/           # Compositor, themes, apps
│   └── apps/              # Additional applications
├── compositor/            # Custom wlroots compositor + themes
├── themes/                # GRUB, Plymouth, SDDM, icons, wallpapers
├── installer/             # Calamares installer config
├── iso/                   # Live ISO builder (mkosi)
└── docs/                  # Documentation
```

## The Five Sisters (Theming)

Each sister represents a color variant:

| Sister | Color Theme | Role |
|--------|-------------|------|
| **Ichika** | Warm Gold | Default / Eldest |
| **Nino** | Passionate Pink | Second |
| **Miku** | Cool Cyan | Third |
| **Yotsuba** | Energetic Green | Fourth |
| **Itsuki** | Gentle Violet | Youngest |

All system themes (GRUB, Plymouth, Compositor, SDDM) support all 5 variants.

## Quick Start

### Prerequisites

- GitHub account (for CI)
- 500 MB+ free disk space (local)
- Ideapad (x86_64) + Pi 4 (ARM64) for testing

### 1. Fork and Configure

```bash
# Fork this repo on GitHub
# Enable GitHub Actions in your fork
# Enable GitHub Pages (for package repository)
```

### 2. Trigger Toolchain Build

Go to Actions → "Build Cross-Compilation Toolchains" → Run workflow.

This builds gcc+glibc cross-compilers for both architectures (~60 min).

### 3. Add Package Recipes

Add recipes to `packages/` following the format:

```yaml
name: "package-name"
version: "1.0.0"
arch: ["x86_64", "aarch64"]
depends: ["glibc", "systemd"]
makedepends: ["gcc", "meson"]
source:
  url: "https://example.com/source.tar.gz"
  sha256: "abc123..."
build: |
  meson setup build --prefix=/usr
  ninja -C build
  DESTDIR=$PKGDIR ninja -C build install
```

### 4. Trigger Package Build

Go to Actions → "Build Packages" → Run workflow.

CI will topologically sort dependencies and build in parallel.

### 5. Build ISO

Go to Actions → "Build Live ISO" → Run workflow.

Produces bootable ISOs for both architectures.

### 6. Test

Go to Actions → "QEMU Boot Test" → Run workflow.

Verifies ISOs boot to login prompt in QEMU.

## Local Development

```bash
# Build single package (requires toolchain)
./ci/build-package.sh packages/core/glibc

# Build ISO locally (requires mkosi, packages)
./ci/build-iso.sh x86_64
```

## Package Manager (Planned)

Custom source-based package manager in `pkgmgr/` with:

- Recipe format (YAML)
- Dependency resolution (topological sort)
- Cross-compilation support
- Binary package cache
- Repository index generation

## Hardware Support

| Device | Architecture | Status |
|--------|-------------|--------|
| Lenovo Ideapad 3 15ADA05 | x86_64 | Primary dev target |
| Raspberry Pi 4 (4 GB) | ARM64 | Primary test target |

## License

MIT — build your own waifu distro.