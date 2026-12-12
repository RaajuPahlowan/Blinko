#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
preview_dir=$(mktemp -d "${TMPDIR:-/tmp}/blinko-docs.XXXXXX")
trap 'rm -rf "$preview_dir"' EXIT
xcrun swiftc -parse-as-library \
  -target "$(uname -m)-apple-macos15.0" \
  Models/Shared.swift Models/Preferences.swift \
  Engine/EyePhysicsEngine.swift Views/Eyes.swift \
  Features/IslandUtilities.swift Features/UtilityPanel.swift \
  Scripts/RenderDocumentation.swift \
  -o "$preview_dir/RenderDocumentation"
"$preview_dir/RenderDocumentation" "$PWD/docs/images"
