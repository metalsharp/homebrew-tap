#!/usr/bin/env python3
"""Keep the MetalSharp casks in step with metalsharp/MetalSharp's GitHub releases.

Each release has two builds of the one MetalSharp.app: x86_64 (MetalSharp-<version>-arm64.dmg, the x86_64 Wine
runtime under Rosetta) and FEX (MetalSharp-<version>-arm64-FEX.dmg, the arm64 Wine runtime with FEX).

  Casks/metalsharp.rb                 the latest release, in the build this Mac already has (x86_64 on a new one)
  Casks/metalsharp-x86_64.rb          the latest release, x86_64 build
  Casks/metalsharp-fex.rb             the latest release, FEX build
  Casks/metalsharp@<version>.rb       one release, x86_64 build
  Casks/metalsharp-fex@<version>.rb   one release, FEX build (releases that have one)

  update-cask.py                      update the latest casks and add the latest release's pinned casks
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
VERSION_RE = re.compile(r"^\d+\.\d+\.\d+$")
TAG_RE = re.compile(r"^v(?P<version>\d+\.\d+\.\d+)$")
SHA256_RE = re.compile(r"^[0-9a-f]{64}$")
PINNED_NAME_RE = re.compile(r"^metalsharp(?P<fex>-fex)?@(?P<version>\d+\.\d+\.\d+)\.rb$")
LATEST = ("metalsharp", "metalsharp-x86_64", "metalsharp-fex")
# scripts/update-mast.py writes this one.
OTHERS = ("mast",)

# Releases are Developer ID signed and notarized from 0.72.0 on, so a cask installs them as released, with no
# quarantine attributes to clear. Pinned casks start at 1.0.0.
OLDEST_PINNED = (1, 0, 0)

DOWNLOAD = "https://github.com/metalsharp/MetalSharp/releases/download/v#{version}/MetalSharp-#{version}"

# One build of one release. {conflicts} is every other MetalSharp cask that can be installed beside it: they all
# install the same MetalSharp.app.
BUILD_TEMPLATE = """\
cask "{token}" do
  version "{version}"
  sha256 "{sha256}"

  url "{download}-{asset}.dmg"
  name "{name}"
  desc "{desc}"
  homepage "https://github.com/metalsharp/MetalSharp"

  livecheck do
{livecheck}
  end

  auto_updates true
  conflicts_with cask: [
{conflicts}
  ]
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "MetalSharp.app"
end
"""

# The latest release in the build this Mac already has, so an upgrade keeps the build. The Wine runtimes the app
# has installed in ~/.metalsharp say which that is; with both there, the one in use (config/active-runtime).
# HOMEBREW_METALSHARP_BUILD=fex or =x86_64 chooses instead.
DETECT_TEMPLATE = """\
cask "metalsharp" do
  metalsharp_home = "#{{Dir.home}}/.metalsharp"
  fex_runtime = File.directory?("#{{metalsharp_home}}/runtime/MetalSharp-Wine.app")
  x86_64_runtime = File.directory?("#{{metalsharp_home}}/runtime/MetalSharp-Wine-x86_64.app")
  active_runtime = "#{{metalsharp_home}}/config/active-runtime"
  fex = case ENV.fetch("HOMEBREW_METALSHARP_BUILD", "").downcase
  when "fex" then true
  when "x86_64" then false
  else
    if fex_runtime && x86_64_runtime
      File.file?(active_runtime) && File.read(active_runtime).strip == "fex"
    else
      fex_runtime
    end
  end

  asset = fex ? "arm64-FEX" : "arm64"

  version "{version}"

  if fex
    sha256 "{fex_sha256}"
  else
    sha256 "{sha256}"
  end

  url "{download}-#{{asset}}.dmg"
  name "MetalSharp"
  desc "Run Windows games through Wine and Metal translation"
  homepage "https://github.com/metalsharp/MetalSharp"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  conflicts_with cask: [
    "metalsharp-fex",
    "metalsharp-x86_64",
  ]
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "MetalSharp.app"
end
"""

BUILDS = {
    False: ("arm64", "x86_64", "Run Windows games through Wine and Metal translation"),
    True: ("arm64-FEX", "FEX", "Run Windows games through Wine with FEX and Metal translation"),
}


def build_cask(version: str, sha256: str, fex: bool, pinned_release: bool) -> tuple[str, str]:
    """A fixed-build cask's token and source."""
    asset, label, desc = BUILDS[fex]
    if pinned_release:
        token = f"metalsharp{'-fex' if fex else ''}@{version}"
        name = f"MetalSharp {version}{' FEX' if fex else ''}"
        livecheck = '    skip "Pinned to one MetalSharp release"'
    else:
        token = f"metalsharp-{'fex' if fex else 'x86_64'}"
        name = f"MetalSharp {label}"
        livecheck = "    url :url\n    strategy :github_latest"
    conflicts = "\n".join(f'    "{other}",' for other in sorted(LATEST) if other != token)
    source = BUILD_TEMPLATE.format(
        token=token,
        version=version,
        sha256=sha256,
        download=DOWNLOAD,
        asset=asset,
        name=name,
        desc=desc,
        livecheck=livecheck,
        conflicts=conflicts,
    )
    return token, source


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


def asset_sha256(release: dict, name: str) -> str | None:
    """The SHA-256 of a release asset, from GitHub's asset digest; None if the release has no such asset."""
    asset = next((item for item in release.get("assets", []) if item.get("name") == name), None)
    if asset is None:
        return None
    digest = str(asset.get("digest", ""))
    if not digest.startswith("sha256:"):
        raise RuntimeError(f"{name} is missing a GitHub SHA-256 digest")
    sha256 = digest.removeprefix("sha256:")
    if not SHA256_RE.fullmatch(sha256):
        raise RuntimeError(f"{name} has an invalid SHA-256 digest")
    return sha256


def release_dmgs(release: dict) -> tuple[str, str, str | None]:
    """The release's version, its x86_64 DMG's SHA-256 and its FEX DMG's (None before the FEX build)."""
    match = TAG_RE.fullmatch(str(release.get("tag_name", "")))
    if not match:
        raise RuntimeError(f"release has an unsupported tag: {release.get('tag_name')!r}")
    version = match.group("version")
    sha256 = asset_sha256(release, f"MetalSharp-{version}-arm64.dmg")
    if sha256 is None:
        raise RuntimeError(f"release v{version} is missing MetalSharp-{version}-arm64.dmg")
    return version, sha256, asset_sha256(release, f"MetalSharp-{version}-arm64-FEX.dmg")


def latest_release() -> tuple[str, str, str]:
    version, sha256, fex_sha256 = release_dmgs(api("latest"))
    if fex_sha256 is None:
        raise RuntimeError(f"release v{version} is missing MetalSharp-{version}-arm64-FEX.dmg")
    return version, sha256, fex_sha256


def release(version: str) -> tuple[str, str, str | None]:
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
    return release_dmgs(data)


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


def write_build(version: str, sha256: str, fex: bool, pinned_release: bool, check: bool) -> bool:
    token, source = build_cask(version, sha256, fex, pinned_release)
    return write(CASKS / f"{token}.rb", source, check)


def pinned(version: str, sha256: str, fex_sha256: str | None, check: bool) -> bool:
    """The release's pinned casks: x86_64, and FEX when the release has that build."""
    changed = write_build(version, sha256, False, True, check)
    fex_path = CASKS / f"metalsharp-fex@{version}.rb"
    if fex_sha256 is not None:
        changed |= write_build(version, fex_sha256, True, True, check)
    elif fex_path.exists():
        print(f"{fex_path.name}: release v{version} has no FEX build", file=sys.stderr)
        changed = True
    return changed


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

    version, sha256, fex_sha256 = latest_release()
    detect = DETECT_TEMPLATE.format(version=version, sha256=sha256, fex_sha256=fex_sha256, download=DOWNLOAD)
    changed = write(CASKS / "metalsharp.rb", detect, args.check)
    changed |= write_build(version, sha256, False, False, args.check)
    changed |= write_build(version, fex_sha256, True, False, args.check)
    changed |= pinned(version, sha256, fex_sha256, args.check)

    # every pinned cask must still match its release, and nothing else belongs in Casks
    if args.check:
        releases: dict[str, tuple[str, str, str | None]] = {version: (version, sha256, fex_sha256)}
        for path in sorted(CASKS.glob("*.rb")):
            if path.stem in LATEST + OTHERS:
                continue
            match = PINNED_NAME_RE.fullmatch(path.name)
            if not match:
                print(f"{path.name} is not a MetalSharp cask name", file=sys.stderr)
                changed = True
                continue
            pinned_version = match.group("version")
            if pinned_version not in releases:
                releases[pinned_version] = release(pinned_version)
            changed |= pinned(*releases[pinned_version], True)

    if args.check:
        if changed:
            return 1
        print(f"MetalSharp casks are current (latest {version})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
