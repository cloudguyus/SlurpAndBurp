#!/usr/bin/env python3
"""Replace the version and sha256 in the Slurp & Burp Homebrew cask."""

import os
import pathlib
import re
import sys


def update_cask(text: str, version: str, sha: str) -> str:
    # Same two substitutions as MacOSCertRev scripts/update-homebrew-cask.py.
    # An already-current cask is returned unchanged so a re-run can skip the commit.
    version_pattern = r'version "[^"]+"'
    sha_pattern = r'sha256 "[^"]+"'
    if re.search(version_pattern, text) is None or re.search(sha_pattern, text) is None:
        raise SystemExit('cask is missing a version "..." or sha256 "..." field')
    updated = re.sub(version_pattern, f'version "{version}"', text, count=1)
    updated = re.sub(sha_pattern, f'sha256 "{sha}"', updated, count=1)
    return updated


def main() -> None:
    path = pathlib.Path(sys.argv[1])
    if not path.is_file():
        raise SystemExit(f"cask not found: {path}")
    text = path.read_text()
    version = os.environ["VERSION"]
    sha = os.environ["SHA256"]
    path.write_text(update_cask(text, version, sha))


if __name__ == "__main__":
    main()
