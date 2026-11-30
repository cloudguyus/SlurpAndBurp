#!/usr/bin/env python3
"""Check the release names and the cask updater without building or publishing."""

import importlib.util
import pathlib
import unittest

_UPDATER = pathlib.Path(__file__).resolve().parent / "update-homebrew-cask.py"
_spec = importlib.util.spec_from_file_location("update_homebrew_cask", _UPDATER)
_module = importlib.util.module_from_spec(_spec)
assert _spec.loader is not None
_spec.loader.exec_module(_module)
update_cask = _module.update_cask

ROOT = pathlib.Path(__file__).resolve().parents[1]
CASK = ROOT / "packaging" / "slurp-and-burp.rb"
PLACEHOLDER_SHA = "0" * 64
ASSET_URL = (
    'url "https://github.com/cloudguyus/SlurpAndBurp/releases/download/'
    'v#{version}/SlurpAndBurp-#{version}-macOS.zip"'
)


class UpdateCaskTests(unittest.TestCase):
    def setUp(self) -> None:
        self.original = CASK.read_text()

    def test_fixture_matches_the_tap_cask_shape(self) -> None:
        self.assertIn('cask "slurp-and-burp" do\n', self.original)
        self.assertIn('  version "1.0.0"\n', self.original)
        self.assertIn(f'  sha256 "{PLACEHOLDER_SHA}"\n', self.original)
        self.assertIn(f"  {ASSET_URL}\n", self.original)
        self.assertIn('  app "SlurpAndBurp.app"\n', self.original)

    def test_v1_0_0_still_rewrites_the_placeholder_checksum(self) -> None:
        # The tap ships version 1.0.0 and 64 zeros. Tag v1.0.0 keeps the
        # version line and must still count as a change because sha256 moves.
        sha = "ab" * 32
        updated = update_cask(self.original, "1.0.0", sha)
        self.assertIn('  version "1.0.0"\n', updated)
        self.assertIn(f'  sha256 "{sha}"\n', updated)
        self.assertNotIn(PLACEHOLDER_SHA, updated)
        self.assertIn(ASSET_URL, updated)
        self.assertIn('app "SlurpAndBurp.app"', updated)

    def test_replaces_a_later_version(self) -> None:
        sha = "cd" * 32
        updated = update_cask(self.original, "1.2.3", sha)
        self.assertIn('version "1.2.3"', updated)
        self.assertNotIn('version "1.0.0"', updated)
        self.assertIn(f'sha256 "{sha}"', updated)
        self.assertIn(ASSET_URL, updated)

    def test_already_current_cask_is_unchanged(self) -> None:
        current = update_cask(self.original, "1.2.3", "b" * 64)
        again = update_cask(current, "1.2.3", "b" * 64)
        self.assertEqual(again, current)

    def test_rejects_a_cask_without_the_quoted_fields(self) -> None:
        with self.assertRaises(SystemExit):
            update_cask('cask "slurp-and-burp" do\nend\n', "1.2.3", "c" * 64)


class ReleaseContractTests(unittest.TestCase):
    def test_workflow_assets_runner_and_tap_path(self) -> None:
        workflow = (ROOT / ".github" / "workflows" / "release.yml").read_text()
        package = (ROOT / "scripts" / "package-macos-release.sh").read_text()
        build = (ROOT / "scripts" / "build-macos-release.sh").read_text()
        readme = (ROOT / "README.md").read_text()
        cask = CASK.read_text()

        self.assertIn('tags:\n      - "v*"', workflow)
        self.assertNotIn("workflow_dispatch", workflow)
        self.assertIn("runs-on: macos-26", workflow)
        self.assertIn("HOMEBREW_TAP_TOKEN", workflow)
        self.assertIn("tap/Casks/slurp-and-burp.rb", workflow)
        self.assertIn('commit -m "slurp-and-burp ${VERSION}"', workflow)
        self.assertIn('gh release view "$tag"', workflow)
        self.assertIn('gh release upload "$tag" "$zip" "$sha_file" --clobber', workflow)
        self.assertIn("gh release create", workflow)
        self.assertIn("git -C tap diff --quiet -- Casks/slurp-and-burp.rb", workflow)
        self.assertIn(ASSET_URL, workflow)
        self.assertIn(
            "SlurpAndBurp-${{ steps.package.outputs.version }}-macOS.zip",
            workflow,
        )
        self.assertIn('sha_file="${zip}.sha256"', workflow)
        self.assertIn("codesign --force --sign -", package)
        self.assertIn('zipname="SlurpAndBurp-${version}-macOS.zip"', package)
        self.assertIn('sha_file="${zipname}.sha256"', package)
        self.assertIn("SlurpAndBurp.app", package)
        self.assertIn("CODE_SIGNING_ALLOWED=NO", build)
        self.assertIn('MARKETING_VERSION="$version"', build)
        self.assertIn("-scheme SlurpAndBurp-macOS", build)
        self.assertNotIn("DEVELOPMENT_TEAM", build)
        self.assertIn(ASSET_URL, cask)
        self.assertIn('version "1.0.0"', cask)
        self.assertIn(f'sha256 "{PLACEHOLDER_SHA}"', cask)
        self.assertIn("brew install --cask cloudguyus/tap/slurp-and-burp", readme)
        self.assertIn("xattr -dr com.apple.quarantine", readme)
        self.assertIn("SlurpAndBurp-<version>-macOS.zip", readme)


if __name__ == "__main__":
    unittest.main()
