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

# Architecture mapping
arch_triplet() {
  case "$1" in
    x86_64) echo "x86_64-linux-gnu" ;;
    aarch64) echo "aarch64-linux-gnu" ;;
    *) error "Unknown arch: $1"; exit 1 ;;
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

  export CC="${triplet}-gcc"
  export CXX="${triplet}-g++"
  export AR="${triplet}-ar"
  export RANLIB="${triplet}-ranlib"
  export STRIP="${triplet}-strip"
  export PKG_CONFIG_PATH="/usr/${triplet}/lib/pkgconfig:/usr/${triplet}/share/pkgconfig"
  export CFLAGS="-O2 -pipe"
  export CXXFLAGS="-O2 -pipe"
  export LDFLAGS="-Wl,-O1"
}

# Parse recipe.yml
parse_recipe() {
  local recipe_file="$1"
  # Uses yq (installed in CI)
  yq eval '.' "$recipe_file"
}