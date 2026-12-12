#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mode="${1:---local}"
case "$mode" in
  --local) identity=- ;;
  --release) : "${BLINKO_SIGN_IDENTITY:?Set Developer ID Application identity}"; : "${BLINKO_NOTARY_PROFILE:?Set notarytool Keychain profile}"; identity="$BLINKO_SIGN_IDENTITY"; [[ "$identity" == 'Developer ID Application:'* ]] || { echo 'Developer ID Application identity required'; exit 1; } ;;
  *) echo 'Usage: Scripts/build.sh [--local|--release]'; exit 2 ;;
esac
xcodebuild -project Blinko.xcodeproj -scheme Blinko -configuration Release -destination 'generic/platform=macOS' -derivedDataPath build ARCHS='arm64 x86_64' ONLY_ACTIVE_ARCH=NO CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM= clean build
mkdir -p dist
rm -rf dist/Blinko.app build/dmg
rm -f dist/Blinko.dmg
/usr/bin/ditto build/Build/Products/Release/Blinko.app dist/Blinko.app
app=dist/Blinko.app
if [[ "$mode" == --release ]]; then
  codesign --force --sign "$identity" --options runtime --timestamp --entitlements Config/Standalone.entitlements "$app"
fi
codesign --verify --deep --strict --verbose=2 "$app"
entitlements=$(codesign -d --entitlements :- "$app" 2>/dev/null)
if grep -q 'com.apple.security.application-groups' <<< "$entitlements"; then echo 'Unexpected App Group'; exit 1; fi
if [[ -n "$(find "$app" -name '*.appex' -print)" ]]; then echo 'Unexpected extension'; exit 1; fi
if [[ "$mode" == --release ]]; then
  /usr/bin/ditto -c -k --keepParent "$app" build/Blinko-notary.zip
  xcrun notarytool submit build/Blinko-notary.zip --keychain-profile "$BLINKO_NOTARY_PROFILE" --wait
  xcrun stapler staple "$app"
  xcrun stapler validate "$app"
  spctl --assess --type execute --verbose=4 "$app"
fi
mkdir -p build/dmg
/usr/bin/ditto "$app" build/dmg/Blinko.app
ln -s /Applications build/dmg/Applications
hdiutil create -volname Blinko -srcfolder build/dmg -ov -format UDZO dist/Blinko.dmg
if [[ "$mode" == --release ]]; then
  codesign --sign "$identity" --timestamp dist/Blinko.dmg
  xcrun notarytool submit dist/Blinko.dmg --keychain-profile "$BLINKO_NOTARY_PROFILE" --wait
  xcrun stapler staple dist/Blinko.dmg
  xcrun stapler validate dist/Blinko.dmg
else
  echo 'LOCAL TEST BUILD: ad-hoc signed, not notarized; Gatekeeper may block downloads.'
fi
lipo -archs "$app/Contents/MacOS/Blinko"
shasum -a 256 dist/Blinko.dmg > dist/Blinko.dmg.sha256
printf '\nCreated dist/Blinko.app and dist/Blinko.dmg\n'
