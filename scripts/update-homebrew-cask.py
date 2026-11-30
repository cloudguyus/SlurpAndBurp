#!/usr/bin/env python3
"""Replace the version and sha256 in the Slurp & Burp Homebrew cask."""

import os
import pathlib
import re
import sys


def update_cask(text: str, version: str, sha: str) -> str:
    # Same two substitutions as MacOSCertRev scripts/update-homebrew-cask.py.
    updated = re.sub(r'version "[^"]+"', f'version "{version}"', text, count=1)
    updated = re.sub(r'sha256 "[^"]+"', f'sha256 "{sha}"', updated, count=1)
    if updated == text:
        raise SystemExit(
            "cask version and sha256 were already current, or the file shape changed"
        )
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
