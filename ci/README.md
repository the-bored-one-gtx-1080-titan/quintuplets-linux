# Quintuplets Linux CI

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│  GitHub Actions (Ubuntu-latest runners)                     │
│  ├── toolchain.yml     → Build cross-compilers (x86_64, ARM64)│
│  ├── packages.yml      → Build all packages in dependency order│
│  ├── repo.yml          → Generate binary package repository  │
│  ├── iso.yml           → Build live ISOs (x86_64 + aarch64)  │
│  └── test.yml          → QEMU boot tests                     │
└─────────────────────────────────────────────────────────────┘
                            │
                    Binary packages (artifacts)
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│  GitHub Pages / Releases → Package repository               │
└─────────────────────────────────────────────────────────────┘
```

## Package Recipe Format

Each package in `packages/` has a `recipe.yml`:

```yaml
name: "package-name"
version: "1.0.0"
arch: ["x86_64", "aarch64"]
depends: ["glibc", "systemd"]
makedepends: ["gcc", "meson"]
source:
  url: "https://example.com/package-1.0.0.tar.gz"
  sha256: "abc123..."
build: |
  meson setup build --prefix=/usr
  ninja -C build
  DESTDIR=$PKGDIR ninja -C build install
```

## Local Development

```bash
# Build single package locally (uses CI toolchain)
./ci/build-package.sh packages/core/glibc

# Build ISO locally
./ci/build-iso.sh x86_64
```