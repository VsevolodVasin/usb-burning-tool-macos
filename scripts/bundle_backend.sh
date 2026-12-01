#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
DEST="${1:?Usage: bundle_backend.sh <new backend directory>}"
ARCH="$(uname -m)"
case "$ARCH" in
  arm64) BREW_LINK_PREFIX=/opt/homebrew ;;
  x86_64) BREW_LINK_PREFIX=/usr/local ;;
  *) echo "Unsupported macOS architecture: $ARCH" >&2; exit 1 ;;
esac
[[ ! -e "$DEST" ]] || { echo "Backend destination already exists: $DEST" >&2; exit 1; }

# Fetch only the reviewed revision. No upstream installer is executed.
REV=a3604ed6d6863d1946d26d0ac8e765aef6f17430
WORK="$(mktemp -d /tmp/usb-burning-backend.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT
git -C "$WORK" init -q
git -C "$WORK" fetch -q --depth=1 https://github.com/khadas/utils.git "$REV"
[[ "$(git -C "$WORK" rev-parse FETCH_HEAD)" == "$REV" ]]
git -C "$WORK" archive FETCH_HEAD aml-flash-tool/flash-tool aml-flash-tool/tools/macos \
  | tar -xf - -C "$WORK"
BACKEND="$WORK/aml-flash-tool"
LIBS="$BACKEND/tools/macos"

patch -d "$BACKEND" -p1 < "$ROOT/khadas-macos.patch"
bash -n "$BACKEND/flash-tool"

if ! command -v brew >/dev/null; then
  echo "Homebrew with libusb-compat is required on the build Mac." >&2
  exit 1
fi
COMPAT="$(brew --prefix libusb-compat)"
USB="$(brew --prefix libusb)"
[[ -f "$COMPAT/lib/libusb-0.1.4.dylib" && -f "$USB/lib/libusb-1.0.0.dylib" ]] || {
  echo "Run 'brew install libusb-compat' on the build Mac." >&2
  exit 1
}
install -m 755 "$COMPAT/lib/libusb-0.1.4.dylib" "$LIBS/"
install -m 755 "$USB/lib/libusb-1.0.0.dylib" "$LIBS/"
mkdir "$BACKEND/licenses"
cp "$COMPAT/COPYING" "$BACKEND/licenses/libusb-compat.txt"
cp "$USB/COPYING" "$BACKEND/licenses/libusb.txt"
brew list --versions libusb-compat libusb > "$BACKEND/licenses/versions.txt"

for name in update aml_image_v2_packer libusb-0.1.4.dylib libusb-1.0.0.dylib; do
  binary="$LIBS/$name"
  lipo -verify_arch "$ARCH" "$binary"
  if [[ "$(lipo -archs "$binary")" != "$ARCH" ]]; then
    lipo "$binary" -thin "$ARCH" -output "$binary.thin"
    install -m 755 "$binary.thin" "$binary"
    rm "$binary.thin"
  fi
done

compat_dep="$(otool -L "$LIBS/libusb-0.1.4.dylib" | awk '/\/libusb-1\.0\.0\.dylib / {print $1}')"
[[ -n "$compat_dep" ]]
install_name_tool -change "$BREW_LINK_PREFIX/opt/libusb-compat/lib/libusb-0.1.4.dylib" \
  '@loader_path/libusb-0.1.4.dylib' "$LIBS/update"
install_name_tool -change "$compat_dep" '@loader_path/libusb-1.0.0.dylib' \
  -id '@loader_path/libusb-0.1.4.dylib' "$LIBS/libusb-0.1.4.dylib"
install_name_tool -id '@loader_path/libusb-1.0.0.dylib' "$LIBS/libusb-1.0.0.dylib"

for name in libusb-1.0.0.dylib libusb-0.1.4.dylib update aml_image_v2_packer; do
  binary="$LIBS/$name"
  if ! otool -L "$binary" | awk 'NR > 1 && $1 !~ /^(@loader_path\/|\/usr\/lib\/|\/System\/Library\/)/ { exit 1 }'; then
    echo "Unexpected dependency in $binary" >&2
    exit 1
  fi
  codesign --force --sign - "$binary"
done
cp -R "$BACKEND" "$DEST"
