#!/usr/bin/env python3
"""Keep the MetalSharp casks in step with metalsharp/MetalSharp's GitHub releases.

Casks/metalsharp.rb follows the latest release. Casks/metalsharp@<version>.rb pins one release, so a specific
version installs with `brew install --cask metalsharp/tap/metalsharp@<version>`. Each run writes the pinned cask of
the latest release too, so every release from now on can be installed by version.

  update-cask.py                      update metalsharp.rb and add the latest release's pinned cask
  update-cask.py --version 1.8.0 ...  add (or refresh) pinned casks for those releases
  update-cask.py --check              fail if any cask doesn't match its release (version and SHA-256)
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

API = "https://api.github.com/repos/metalsharp/MetalSharp/releases"
CASKS = Path(__file__).resolve().parents[1] / "Casks"
CASK = CASKS / "metalsharp.rb"
VERSION_RE = re.compile(r"^\d+\.\d+\.\d+$")
TAG_RE = re.compile(r"^v(?P<version>\d+\.\d+\.\d+)$")
SHA256_RE = re.compile(r"^[0-9a-f]{64}$")
PINNED_NAME_RE = re.compile(r"^metalsharp@(?P<version>\d+\.\d+\.\d+)\.rb$")

# Releases are Developer ID signed and notarized from 0.72.0 on, so a cask installs them as released, with no
# quarantine attributes to clear. Pinned casks start at 1.0.0.
OLDEST_PINNED = (1, 0, 0)

PINNED_TEMPLATE = """\
cask "metalsharp@{version}" do
  version "{version}"
  sha256 "{sha256}"

  url "https://github.com/metalsharp/MetalSharp/releases/download/v#{{version}}/MetalSharp-#{{version}}-arm64.dmg"
  name "MetalSharp {version}"
  desc "Run Windows games through Wine and Metal translation"
  homepage "https://github.com/metalsharp/MetalSharp"

  livecheck do
    skip "Pinned to one MetalSharp release"
  end

  auto_updates true
  conflicts_with cask: "metalsharp"
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "MetalSharp.app"
end
"""


def api(path: str) -> dict:
    headers = {
        "Accept": "application/vnd.github+json",
        "User-Agent": "metalsharp-homebrew-tap",
        "X-GitHub-Api-Version": "2022-11-28",
    }
    if token := os.environ.get("GITHUB_TOKEN"):
        headers["Authorization"] = f"Bearer {token}"
    request = urllib.request.Request(f"{API}/{path}", headers=headers)
    with urllib.request.urlopen(request, timeout=30) as response:
        return json.load(response)


def release_dmg(release: dict) -> tuple[str, str]:
    """The release's version and its arm64 DMG's SHA-256, from GitHub's asset digest."""
    match = TAG_RE.fullmatch(str(release.get("tag_name", "")))
    if not match:
        raise RuntimeError(f"release has an unsupported tag: {release.get('tag_name')!r}")
    version = match.group("version")
    expected_name = f"MetalSharp-{version}-arm64.dmg"
    asset = next((item for item in release.get("assets", []) if item.get("name") == expected_name), None)
    if asset is None:
        raise RuntimeError(f"release v{version} is missing {expected_name}")
    digest = str(asset.get("digest", ""))
    if not digest.startswith("sha256:"):
        raise RuntimeError(f"{expected_name} is missing a GitHub SHA-256 digest")
    sha256 = digest.removeprefix("sha256:")
    if not SHA256_RE.fullmatch(sha256):
        raise RuntimeError(f"{expected_name} has an invalid SHA-256 digest")
    return version, sha256


def latest_release() -> tuple[str, str]:
    return release_dmg(api("latest"))


def release(version: str) -> tuple[str, str]:
    if not VERSION_RE.fullmatch(version):
        raise RuntimeError(f"not a MetalSharp version: {version!r} (expected X.Y.Z)")
    if tuple(int(part) for part in version.split(".")) < OLDEST_PINNED:
        raise RuntimeError(f"pinned casks start at {'.'.join(map(str, OLDEST_PINNED))}, not {version}")
    try:
        data = api(f"tags/v{version}")
    except urllib.error.HTTPError as error:
        if error.code == 404:
            raise RuntimeError(f"MetalSharp has no release v{version}") from None
        raise
    if data.get("draft") or data.get("prerelease"):
        raise RuntimeError(f"v{version} is not a published release")
    return release_dmg(data)


def replace_exact(source: str, pattern: str, replacement: str, label: str) -> str:
    updated, count = re.subn(pattern, replacement, source, count=1, flags=re.MULTILINE)
    if count != 1:
        raise RuntimeError(f"expected exactly one {label} stanza, found {count}")
    return updated


def cask_fields(path: Path) -> tuple[str, str]:
    source = path.read_text(encoding="utf-8")
    version = re.search(r'^  version "([^"]+)"$', source, flags=re.MULTILINE)
    sha256 = re.search(r'^  sha256 "([0-9a-f]+)"$', source, flags=re.MULTILINE)
    if not version or not sha256:
        raise RuntimeError(f"{path.name} has no version or sha256 stanza")
    return version.group(1), sha256.group(1)


def write(path: Path, text: str, check: bool) -> bool:
    """Writes path (unless check); whether it changed."""
    if path.exists() and path.read_text(encoding="utf-8") == text:
        return False
    if check:
        print(f"{path.name} is outdated", file=sys.stderr)
    else:
        path.write_text(text, encoding="utf-8")
        print(f"Updated {path.name}")
    return True


def pinned(version: str, sha256: str, check: bool) -> bool:
    return write(CASKS / f"metalsharp@{version}.rb", PINNED_TEMPLATE.format(version=version, sha256=sha256), check)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true", help="fail instead of modifying an outdated cask")
    parser.add_argument("--version", nargs="+", metavar="X.Y.Z", help="add pinned casks for these releases")
    args = parser.parse_args()

    if args.version:
        changed = False
        for version in args.version:
            changed |= pinned(*release(version), args.check)
        return 1 if args.check and changed else 0

    version, sha256 = latest_release()
    source = CASK.read_text(encoding="utf-8")
    updated = replace_exact(source, r'^  version "[^"]+"$', f'  version "{version}"', "version")
    updated = replace_exact(updated, r'^  sha256 "[0-9a-f]+"$', f'  sha256 "{sha256}"', "sha256")
    changed = write(CASK, updated, args.check)
    changed |= pinned(version, sha256, args.check)

    # every pinned cask must still match its release
    if args.check:
        for path in sorted(CASKS.glob("metalsharp@*.rb")):
            match = PINNED_NAME_RE.fullmatch(path.name)
            if not match:
                print(f"{path.name} is not named metalsharp@X.Y.Z.rb", file=sys.stderr)
                changed = True
                continue
            want = release(match.group("version"))
            if cask_fields(path) != want:
                print(f"{path.name} doesn't match release v{want[0]}", file=sys.stderr)
                changed = True

    if args.check:
        if changed:
            return 1
        print(f"MetalSharp casks are current (latest {version})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
