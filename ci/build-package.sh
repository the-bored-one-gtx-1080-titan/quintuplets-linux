#!/usr/bin/env bash
# Build a single package locally using CI toolchain
# Usage: ./ci/build-package.sh packages/core/glibc

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

PKG_DIR="${1:-}"
if [[ -z "$PKG_DIR" || ! -d "$PKG_DIR" ]]; then
  error "Usage: $0 <package-directory>"
  exit 1
fi

RECIPE_FILE="$PKG_DIR/recipe.yml"
if [[ ! -f "$RECIPE_FILE" ]]; then
  error "No recipe.yml found in $PKG_DIR"
  exit 1
fi

# Parse recipe
NAME=$(yq eval '.name' "$RECIPE_FILE")
VERSION=$(yq eval '.version' "$RECIPE_FILE")
ARCHS=$(yq eval '.arch[]' "$RECIPE_FILE")
DEPENDS=$(yq eval '.depends[]' "$RECIPE_FILE" 2>/dev/null || true)
MAKEDEPENDS=$(yq eval '.makedepends[]' "$RECIPE_FILE" 2>/dev/null || true)
SOURCE_URL=$(yq eval '.source.url' "$RECIPE_FILE")
SOURCE_SHA256=$(yq eval '.source.sha256' "$RECIPE_FILE")
BUILD_SCRIPT=$(yq eval '.build' "$RECIPE_FILE")

log "Building $NAME-$VERSION for ${ARCHS[*]}"

for ARCH in $ARCHS; do
  log "Building for $ARCH..."

  # Setup build directory
  BUILD_DIR="$(mktemp -d)"
  PKGDIR="$BUILD_DIR/pkg"
  SRCDIR="$BUILD_DIR/src"
  mkdir -p "$PKGDIR" "$SRCDIR"

  # Fetch source
  fetch_source "$SOURCE_URL" "$SOURCE_SHA256" "$SRCDIR/source.tar.gz"
  tar -xzf "$SRCDIR/source.tar.gz" -C "$SRCDIR" --strip-components=1

  # Setup cross environment
  setup_cross_env "$ARCH"

  # Install build dependencies (from local repo)
  for dep in $MAKEDEPENDS; do
    log "Installing build dependency: $dep"
    # TODO: install from local binary repo
  done

  # Run build
  cd "$SRCDIR"
  eval "$BUILD_SCRIPT"

  # Package
  PKG_FILE="$NAME-$VERSION-$ARCH.pkg.tar.zst"
  cd "$PKGDIR"
  tar --zstd -cf "../$PKG_FILE" .

  success "Built $PKG_FILE"

  # Cleanup
  rm -rf "$BUILD_DIR"
done