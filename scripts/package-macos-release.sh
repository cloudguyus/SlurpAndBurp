#!/bin/bash
# Ad-hoc sign the Release .app, zip it, and write a .sha256 sidecar.
# Usage: scripts/package-macos-release.sh <path-to-SlurpAndBurp.app> <version>
set -euo pipefail

app="${1:?path to SlurpAndBurp.app required}"
version="${2:?version required, for example 1.2.3}"
if ! [[ "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]]; then
  echo "Version must look like 1.2.3 (the v* tag with the leading v removed). Got: $version" >&2
  exit 1
fi

root="$(cd "$(dirname "$0")/.." && pwd)"
if [[ "$app" != /* ]]; then
  app="$root/$app"
fi
cd "$root"

if [[ ! -d "$app" ]]; then
  echo "App not found: $app" >&2
  exit 1
fi
if [[ "$(basename "$app")" != "SlurpAndBurp.app" ]]; then
  echo "Expected SlurpAndBurp.app (PRODUCT_NAME of SlurpAndBurp-macOS). Got: $(basename "$app")" >&2
  exit 1
fi

short="$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")"
if [[ "$short" != "$version" ]]; then
  echo "CFBundleShortVersionString is $short, expected $version" >&2
  exit 1
fi

binary="$app/Contents/MacOS/SlurpAndBurp"
if [[ ! -f "$binary" ]]; then
  echo "App binary not found: $binary" >&2
  exit 1
fi

require_slices() {
  local file="$1"
  local archs="$2"
  local required
  for required in arm64 x86_64; do
    case " $archs " in
      *" $required "*) ;;
      *)
        echo "Missing $required slice: $file (lipo -archs: $archs)" >&2
        exit 1
        ;;
    esac
  done
}

archs="$(lipo -archs "$binary")"
echo "lipo -archs $binary: $archs"
require_slices "$binary" "$archs"
while IFS= read -r -d '' candidate; do
  if [[ "$candidate" == "$binary" ]]; then
    continue
  fi
  if ! candidate_archs="$(lipo -archs "$candidate" 2>/dev/null)"; then
    continue
  fi
  echo "lipo -archs $candidate: $candidate_archs"
  require_slices "$candidate" "$candidate_archs"
done < <(find "$app" -type f -print0)

# Ad-hoc signature. There is no Developer ID certificate, and the app is not notarized.
codesign --force --sign - "$app"
codesign --verify --verbose=2 "$app"
signature="$(codesign -dv "$app" 2>&1 || true)"
echo "$signature"
case "$signature" in
  *Signature=adhoc*|*flags=0x2\(adhoc\)*) ;;
  *)
    echo "Expected an ad-hoc signature (codesign --sign -)." >&2
    exit 1
    ;;
esac

zipname="SlurpAndBurp-${version}-macOS.zip"
ditto -c -k --keepParent "$app" "$zipname"
check_dir="$(mktemp -d)"
ditto -x -k "$zipname" "$check_dir"
if [[ ! -d "$check_dir/SlurpAndBurp.app" ]]; then
  echo "Zip must contain SlurpAndBurp.app at the top level for the cask app stanza" >&2
  exit 1
fi
rm -rf "$check_dir"
sha_file="${zipname}.sha256"
sha="$(shasum -a 256 "$zipname" | tee "$sha_file" | awk '{print $1}')"
echo "sha256=$sha"

if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  {
    echo "version=$version"
    echo "sha256=$sha"
    echo "zip=$zipname"
    echo "sha256_file=$sha_file"
  } >> "$GITHUB_OUTPUT"
fi
