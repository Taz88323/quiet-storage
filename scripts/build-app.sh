#!/bin/zsh
# Build Quiet Storage.app (universal) and a release zip in ./dist.
# Usage: scripts/build-app.sh 1.0.0
set -euo pipefail

VERSION=${1:?usage: build-app.sh <version>}
ROOT=${0:A:h:h}
DIST="$ROOT/dist"
APP="$DIST/Quiet Storage.app"

cd "$ROOT"
rm -rf "$DIST"
mkdir -p "$APP/Contents/MacOS"

for arch in arm64 x86_64; do
  swift build -c release --triple "$arch-apple-macosx13.0" --scratch-path ".build/$arch"
done
lipo -create -output "$APP/Contents/MacOS/QuietStorage" \
  .build/arm64/release/QuietStorage .build/x86_64/release/QuietStorage

# Drop toolchain rpaths (they point into the build machine's home folder and aren't
# needed: the app only links system libraries). Keep /usr/lib/swift.
BIN="$APP/Contents/MacOS/QuietStorage"
for rp in ${(f)"$(otool -l "$BIN" | awk '/cmd LC_RPATH/{getline; getline; print $2}' | sort -u)"}; do
  [[ $rp == /usr/lib/swift ]] && continue
  install_name_tool -delete_rpath "$rp" "$BIN" 2>/dev/null
done
# Drop debug symbols, which record the build machine's source paths.
strip -S -x "$BIN"
if LC_ALL=C grep -q -a "$HOME" "$BIN"; then
  echo "error: binary still contains $HOME" >&2
  exit 1
fi

sed "s/__VERSION__/$VERSION/g" Resources/Info.plist > "$APP/Contents/Info.plist"
plutil -lint "$APP/Contents/Info.plist" >/dev/null

# Ad-hoc signature: no Apple Developer ID, so Gatekeeper will ask on first launch.
codesign --force --sign - --timestamp=none "$APP"

ditto -c -k --norsrc --noextattr --noqtn --keepParent "$APP" "$DIST/QuietStorage-$VERSION.zip"
shasum -a 256 "$DIST/QuietStorage-$VERSION.zip" | tee "$DIST/QuietStorage-$VERSION.zip.sha256"
lipo -archs "$APP/Contents/MacOS/QuietStorage"
