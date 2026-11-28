#!/usr/bin/env bash
# Common functions for CI scripts

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${BLUE}[INFO]${NC} $*"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; }
success() { echo -e "${GREEN}[OK]${NC} $*"; }

# Architecture mapping (matches crosstool-ng triplets produced by toolchain.yml)
arch_triplet() {
  case "$1" in
    x86_64) echo "x86_64-unknown-linux-gnu" ;;
    aarch64) echo "aarch64-linux-gnu" ;;
    *) error "Unknown arch: $1"; exit 1 ;;
  esac
}

# Build machine triplet (the runner arch, native)
build_triplet() {
  case "$(uname -m)" in
    x86_64) echo "x86_64-unknown-linux-gnu" ;;
    aarch64) echo "aarch64-linux-gnu" ;;
    *) error "Unknown build arch: $(uname -m)"; exit 1 ;;
  esac
}

arch_qemu() {
  case "$1" in
    x86_64) echo "qemu-system-x86_64" ;;
    aarch64) echo "qemu-system-aarch64" ;;
    *) error "Unknown arch: $1"; exit 1 ;;
  esac
}

# Download and verify source
fetch_source() {
  local url="$1" sha256="$2" dest="$3"
  log "Downloading $url"
  curl -L -o "$dest" "$url"
  echo "$sha256  $dest" | sha256sum -c -
}

# Setup cross-compilation environment
setup_cross_env() {
  local arch="$1"
  local triplet=$(arch_triplet "$arch")
  local btriplet=$(build_triplet)

  export CHOST="$triplet"
  export CBUILD="$btriplet"
  export ARCH="$arch"

  # When building for the runner's native arch, use the system toolchain
  # directly instead of a (disk-heavy) cross-compiler.
  if [ "$arch" = "$(uname -m)" ]; then
    export CC="ccache gcc"
    export CXX="ccache g++"
    export AR="ar"
    export RANLIB="ranlib"
    export STRIP="strip"
    export CROSS_COMPILE=""
    export PKG_CONFIG_PATH="/usr/lib/pkgconfig:/usr/share/pkgconfig"
    export MESON_CROSS_ARGS=""

    # Multiarch include path where Ubuntu keeps kernel headers (asm/, etc.)
    MULTIARCH_INCLUDE="/usr/include/$(uname -m)-linux-gnu"
    export MULTIARCH_INCLUDE

    # For native builds, glibc's --with-headers=/usr/${CHOST}/include doesn't
    # exist on Ubuntu; kernel headers are at /usr/include. Symlink so glibc
    # finds linux/ and asm/ subdirs directly.
    sudo mkdir -p "/usr/${CHOST}"
    sudo ln -sfn /usr/include "/usr/${CHOST}/include" 2>/dev/null || true
    # Ensure asm/ headers are reachable via the include path
    sudo ln -sfn x86_64-linux-gnu/asm /usr/include/asm 2>/dev/null || true
  else
    # Use the bare cross-compiler (no ccache wrapper) so meson can properly
    # detect cross-compilation via the compiler's target triplet.
    export CC="${triplet}-gcc"
    export CXX="${triplet}-g++"
    export AR="${triplet}-ar"
    export RANLIB="${triplet}-ranlib"
    export STRIP="${triplet}-strip"
    export CROSS_COMPILE="${triplet}-"
    export PKG_CONFIG_PATH="/usr/${triplet}/lib/pkgconfig:/usr/${triplet}/share/pkgconfig"

    # Generate a meson cross-info file so meson correctly detects
    # cross-compilation. Meson's auto-detection fails here because it
    # cannot run the compiled test binary on the build host.
    MESON_CROSS_FILE="$(mktemp)"
    cat > "$MESON_CROSS_FILE" <<EOF
[binaries]
c = '${triplet}-gcc'
cpp = '${triplet}-g++'
ar = '${triplet}-ar'
ranlib = '${triplet}-ranlib'
strip = '${triplet}-strip'
pkgconfig = '/usr/bin/pkg-config'

[host_machine]
system = 'linux'
cpu_family = '${arch}'
cpu = '${arch}'
endian = 'little'
sysroot = '/usr/${triplet}'
EOF
    export MESON_CROSS_FILE
    # meson_setup_cross_args expands to --cross-file <file> for cross builds,
    # empty string for native builds.
    MESON_CROSS_ARGS="--cross-file ${MESON_CROSS_FILE}"
    export MESON_CROSS_ARGS
  fi

  if [ -n "${MULTIARCH_INCLUDE:-}" ]; then
    export CFLAGS="-O2 -pipe -I${MULTIARCH_INCLUDE} -fno-inline-functions"
    export CXXFLAGS="-O2 -pipe -I${MULTIARCH_INCLUDE}"
  else
    export CFLAGS="-O2 -pipe"
    export CXXFLAGS="-O2 -pipe"
  fi
  export LDFLAGS="-Wl,-O1"
}

# Parse recipe.yml
parse_recipe() {
  local recipe_file="$1"
  # Uses yq (installed in CI)
  yq eval '.' "$recipe_file"
}