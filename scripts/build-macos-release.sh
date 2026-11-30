#!/bin/bash
# Release build of the Mac app. The version argument is the tag without the
# leading v (v1.2.3 -> 1.2.3). No Apple Developer team: the product is unsigned
# here and scripts/package-macos-release.sh ad-hoc signs it afterwards.
set -euo pipefail

version="${1:?version required, for example 1.2.3}"
if ! [[ "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]]; then
  echo "Version must look like 1.2.3 (the v* tag with the leading v removed). Got: $version" >&2
  exit 1
fi

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"

# generic/platform=macOS with ARCHS produces one app containing arm64 and x86_64.
# Signing stays off so xcodebuild does not ask for a development team.
xcodebuild build \
  -project App/SlurpAndBurp.xcodeproj \
  -scheme SlurpAndBurp-macOS \
  -configuration Release \
  -destination 'generic/platform=macOS' \
  -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  ARCHS="arm64 x86_64" \
  ONLY_ACTIVE_ARCH=NO \
  MARKETING_VERSION="$version" \
  CURRENT_PROJECT_VERSION="$version"
