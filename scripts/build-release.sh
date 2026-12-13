#!/usr/bin/env bash
set -euo pipefail

# Cross-compiles libztemporal (C-ABI v1) for 9 static (.a/.lib) + 5 dynamic (.so/.dll)
# targets and packs EVERYTHING into ONE unified archive:
#   dist/v<VERSION>/libztemporal-v<VERSION>.tar.gz

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT_DIR"

VERSION="$(grep -E '^\s*\.version\s*=' build.zig.zon | head -n1 | sed -E 's/.*"([^"]+)".*/\1/')"
TAG="v${VERSION}"
DIST_DIR="$ROOT_DIR/dist/${TAG}"
STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

mkdir -p "$DIST_DIR" "$STAGE_DIR/include" "$STAGE_DIR/lib"
cp include/ztemporal.h "$STAGE_DIR/include/ztemporal.h"

STATIC_TARGETS=(
  x86_64-linux-musl
  aarch64-linux-musl
  riscv64-linux-musl
  aarch64-macos
  x86_64-macos
  x86_64-freebsd
  aarch64-freebsd
)

DYNAMIC_TARGETS=(
  x86_64-linux-gnu
  aarch64-linux-gnu
  riscv64-linux-gnu
)

WINDOWS_TARGETS=(
  x86_64-windows-gnu
  aarch64-windows-gnu
)

echo "=== Building libztemporal ${TAG} (9 static + 5 dynamic targets, ReleaseFast) ==="

for t in "${STATIC_TARGETS[@]}"; do
  echo "--> [$t] Building libztemporal.a..."
  OUT_PREFIX="$STAGE_DIR/tmp-$t"
  zig build lib -Dlinkage=static -Doptimize=ReleaseFast -Dtarget="$t" --prefix "$OUT_PREFIX"
  mkdir -p "$STAGE_DIR/lib/$t"
  cp -a "$OUT_PREFIX/lib/libztemporal.a" "$STAGE_DIR/lib/$t/"
  rm -rf "$OUT_PREFIX"
done

for t in "${DYNAMIC_TARGETS[@]}"; do
  echo "--> [$t] Building libztemporal.so..."
  OUT_PREFIX="$STAGE_DIR/tmp-$t"
  zig build lib -Dlinkage=dynamic -Doptimize=ReleaseFast -Dtarget="$t" --prefix "$OUT_PREFIX"
  mkdir -p "$STAGE_DIR/lib/$t"
  cp -a "$OUT_PREFIX/lib/libztemporal.so"* "$STAGE_DIR/lib/$t/"
  rm -rf "$OUT_PREFIX"
done

for t in "${WINDOWS_TARGETS[@]}"; do
  echo "--> [$t] Building static ztemporal.lib..."
  OUT_PREFIX="$STAGE_DIR/tmp-${t}-static"
  zig build lib -Dlinkage=static -Doptimize=ReleaseFast -Dtarget="$t" --prefix "$OUT_PREFIX"
  mkdir -p "$STAGE_DIR/lib/$t"
  cp -a "$OUT_PREFIX/lib/"*ztemporal* "$STAGE_DIR/lib/$t/"
  rm -rf "$OUT_PREFIX"

  echo "--> [$t] Building dynamic ztemporal.dll..."
  OUT_PREFIX="$STAGE_DIR/tmp-${t}-dyn"
  zig build lib -Dlinkage=dynamic -Doptimize=ReleaseFast -Dtarget="$t" --prefix "$OUT_PREFIX"
  mkdir -p "$STAGE_DIR/lib/${t}-shared"
  [ -d "$OUT_PREFIX/bin" ] && cp -a "$OUT_PREFIX/bin/"*ztemporal* "$STAGE_DIR/lib/${t}-shared/" || true
  [ -d "$OUT_PREFIX/lib" ] && cp -a "$OUT_PREFIX/lib/"*ztemporal* "$STAGE_DIR/lib/${t}-shared/" || true
  rm -rf "$OUT_PREFIX"
done

ARCHIVE="libztemporal-${TAG}.tar.gz"
tar -czf "$DIST_DIR/$ARCHIVE" -C "$STAGE_DIR" include lib

echo ""
echo "=== Generating SHA256SUMS.txt ==="
(cd "$DIST_DIR" && sha256sum "$ARCHIVE" > SHA256SUMS.txt && cat SHA256SUMS.txt)
echo ""
echo "OK: dist/${TAG}/${ARCHIVE} ($(du -h "$DIST_DIR/$ARCHIVE" | awk '{print $1}'))"
