#!/bin/bash
# Standalone universal build using Command Line Tools; no xcodebuild required.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $# -ne 0 ]]; then
  echo 'Usage: bash Scripts/build-cli.sh'
  exit 2
fi
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Library/Developer/CommandLineTools}"
if [[ ! -d "$DEVELOPER_DIR" ]]; then
  echo 'Install Apple Command Line Tools with xcode-select --install, then retry.' >&2
  exit 1
fi
sdk_path=$(xcrun --sdk macosx --show-sdk-path)
sdk_version=$(xcrun --sdk macosx --show-sdk-version)
if (( ${sdk_version%%.*} < 15 )); then
  echo 'A macOS 15 or newer SDK is required. Update Command Line Tools and retry.' >&2
  exit 1
fi
swift_version=$(xcrun swiftc --version 2>&1)
if [[ ! "$swift_version" =~ Swift\ version\ ([0-9]+) ]] || (( ${BASH_REMATCH[1]:-0} < 6 )); then
  echo 'Swift 6 or newer is required. Update Command Line Tools and retry.' >&2
  exit 1
fi

mkdir -p build/cli
cli_work=$(mktemp -d "$PWD/build/cli/package.XXXXXX")
trap 'rm -rf "$cli_work"' EXIT
sources=(
  BlinkoApp.swift
  Models/Shared.swift Models/Preferences.swift
  Engine/EyePhysicsEngine.swift
  Views/Eyes.swift Views/SettingsView.swift
  Features/IslandUtilities.swift Features/UtilityPanel.swift
  Windowing/OverlayManager.swift
)
for arch in arm64 x86_64; do
  echo "Building $arch with the standalone toolchain..."
  xcrun swiftc -swift-version 6 -O -whole-module-optimization -parse-as-library \
    -module-name Blinko -sdk "$sdk_path" -target "$arch-apple-macos15.0" \
    "${sources[@]}" -o "$cli_work/Blinko-$arch"
done

app="$cli_work/dmg/Blinko.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
xcrun lipo -create "$cli_work/Blinko-arm64" "$cli_work/Blinko-x86_64" -output "$app/Contents/MacOS/Blinko"
/usr/bin/ditto Config/App-Info.plist "$app/Contents/Info.plist"
plist="$app/Contents/Info.plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleDevelopmentRegion en' "$plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleExecutable Blinko' "$plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleIdentifier com.yourname.blinko' "$plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleName Blinko' "$plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleURLTypes:0:CFBundleURLName com.yourname.blinko' "$plist"
/usr/libexec/PlistBuddy -c 'Set :LSMinimumSystemVersion 15.0' "$plist"
plutil -lint "$plist"
codesign --force --sign - --options runtime --entitlements Config/Standalone.entitlements "$app"
codesign --verify --deep --strict --verbose=2 "$app"
xcrun lipo "$app/Contents/MacOS/Blinko" -verify_arch arm64 x86_64
entitlements=$(codesign -d --entitlements :- "$app" 2>/dev/null)
if [[ "$entitlements" == *com.apple.security.application-groups* ]]; then
  echo 'Unexpected App Group entitlement.' >&2
  exit 1
fi
if [[ -n "$(find "$app" -name '*.appex' -print)" ]]; then
  echo 'Unexpected embedded extension.' >&2
  exit 1
fi
ln -s /Applications "$cli_work/dmg/Applications"
hdiutil create -volname Blinko -srcfolder "$cli_work/dmg" -ov -format UDZO "$cli_work/Blinko.dmg"

# Publish only after compilation, signing, verification, and packaging succeed.
mkdir -p dist
rm -rf dist/Blinko.app
/usr/bin/ditto "$app" dist/Blinko.app
mv -f "$cli_work/Blinko.dmg" dist/Blinko.dmg
shasum -a 256 dist/Blinko.dmg > dist/Blinko.dmg.sha256
printf '\nCreated dist/Blinko.app, dist/Blinko.dmg, and dist/Blinko.dmg.sha256\n'
echo 'Universal local test build: ad-hoc signed, not notarized.'
