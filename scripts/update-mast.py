#!/usr/bin/env python3
"""Keep Casks/mast.rb in step with metalsharp/mast's latest GitHub release.

A release has two builds of the one Mast.app: Mast-<version>-arm64.dmg for macOS 27 and later, and
Mast-<version>-x86_64.dmg, which runs with Rosetta 2, for macOS 15 and 26. The cask takes the one for the Mac.

  update-mast.py            write the cask for the latest release
  update-mast.py --check    fail if the cask doesn't match that release (version and SHA-256)
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import urllib.request
from pathlib import Path

LATEST = "https://api.github.com/repos/metalsharp/mast/releases/latest"
CASK = Path(__file__).resolve().parents[1] / "Casks" / "mast.rb"
TAG_RE = re.compile(r"^v(?P<version>\d+\.\d+\.\d+)$")
DIGEST_RE = re.compile(r"^sha256:(?P<sha256>[0-9a-f]{64})$")

# A zap leaves ~/Library/Application Support/Mast/Containers alone: games, saves and sign-ins are in there.
TEMPLATE = """\
cask "mast" do
  version "{version}"

  on_tahoe :or_older do
    sha256 "{x86_64}"

    url "https://github.com/metalsharp/mast/releases/download/v#{{version}}/Mast-#{{version}}-x86_64.dmg"

    caveats do
      requires_rosetta
    end
  end
  on_golden_gate :or_newer do
    sha256 "{arm64}"

    url "https://github.com/metalsharp/mast/releases/download/v#{{version}}/Mast-#{{version}}-arm64.dmg"
  end

  name "Mast"
  desc "Run Windows programs and games"
  homepage "https://github.com/metalsharp/mast"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "Mast.app"
  binary "#{{appdir}}/Mast.app/Contents/Frameworks/mast.framework/Helpers/mast"

  uninstall launchctl: "framework.mast.apps",
            quit:      "framework.mast.desk"

  zap trash: [
    "~/Applications/Mast",
    "~/Library/Application Support/Mast/App",
    "~/Library/Application Support/Mast/choices.conf",
    "~/Library/Application Support/Mast/Host",
    "~/Library/Application Support/Mast/last-game.conf",
    "~/Library/Caches/Mast",
    "~/Library/Logs/Mast",
    "~/Library/Preferences/framework.mast.desk.plist",
    "~/Library/Preferences/framework.mast.host.plist",
  ]
end
"""


def latest() -> dict:
    headers = {"Accept": "application/vnd.github+json", "User-Agent": "metalsharp-homebrew-tap", "X-GitHub-Api-Version": "2022-11-28"}
    if token := os.environ.get("GITHUB_TOKEN"):
        headers["Authorization"] = f"Bearer {token}"
    with urllib.request.urlopen(urllib.request.Request(LATEST, headers=headers), timeout=30) as response:
        return json.load(response)


def cask(release: dict) -> tuple[str, str]:
    """The release's version, and the cask for it."""
    match = TAG_RE.fullmatch(str(release.get("tag_name", "")))
    if not match:
        raise RuntimeError(f"release has an unsupported tag: {release.get('tag_name')!r}")
    version = match.group("version")
    digests = {}
    for arch in ("arm64", "x86_64"):
        name = f"Mast-{version}-{arch}.dmg"
        asset = next((item for item in release.get("assets", []) if item.get("name") == name), None)
        digest = DIGEST_RE.fullmatch(str((asset or {}).get("digest", "")))
        if not digest:
            raise RuntimeError(f"release v{version} has no {name} with a SHA-256 digest")
        digests[arch] = digest.group("sha256")
    return version, TEMPLATE.format(version=version, **digests)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true", help="fail instead of modifying an outdated cask")
    check = parser.parse_args().check
    version, source = cask(latest())
    if CASK.exists() and CASK.read_text(encoding="utf-8") == source:
        print(f"Mast's cask is current ({version})")
        return 0
    if check:
        print(f"{CASK.name} is outdated", file=sys.stderr)
        return 1
    CASK.write_text(source, encoding="utf-8")
    print(f"Updated {CASK.name}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
