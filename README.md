# MetalSharp Homebrew Tap

Official Homebrew casks for [MetalSharp](https://github.com/metalsharp/MetalSharp), a macOS application for running Windows games through Wine and Metal translation, for [Mast](#mast), and the formula for [MetalCL](#metalcl).

## Install

MetalSharp comes in two builds of the same `MetalSharp.app`:

| Build | Wine runtime | Install |
| --- | --- | --- |
| x86_64 | x86_64 Wine under Rosetta | `brew install --cask metalsharp/tap/metalsharp-x86_64` |
| FEX | arm64 Wine with FEX | `brew install --cask metalsharp/tap/metalsharp-fex` |

Or let Homebrew choose:

```bash
brew install --cask metalsharp/tap/metalsharp
```

`metalsharp` installs the build this Mac already uses: FEX if MetalSharp's arm64 Wine runtime is the one in
`~/.metalsharp`, x86_64 if the x86_64 runtime is, and with both there the one MetalSharp is set to use. On a Mac
that never had MetalSharp it installs the x86_64 build. To choose yourself with this cask, set
`HOMEBREW_METALSHARP_BUILD` to `fex` or `x86_64`:

```bash
HOMEBREW_METALSHARP_BUILD=fex brew install --cask metalsharp/tap/metalsharp
```

Homebrew adds this tap automatically and installs `MetalSharp.app` in `/Applications`. MetalSharp releases are
signed with a Developer ID and notarized by Apple, so the casks install the app exactly as released.

The three casks are the same app in `/Applications`, so install one of them. To change build, uninstall the cask
you have and install the other (your games and settings in `~/.metalsharp` stay):

```bash
brew uninstall --cask metalsharp/tap/metalsharp-x86_64
brew install --cask metalsharp/tap/metalsharp-fex
```

## Upgrade

```bash
brew upgrade --cask --greedy
```

An upgrade keeps your build: `metalsharp-x86_64` and `metalsharp-fex` always take their own, and `metalsharp`
takes the one in use when the upgrade runs.

MetalSharp also updates itself in the app. Because of that, Homebrew skips it in a plain `brew upgrade` unless
`--greedy` is passed.

## Install a specific version

Each release from 1.0.0 on has its own casks, `metalsharp@<version>` (x86_64 build) and
`metalsharp-fex@<version>` (FEX build):

```bash
brew install --cask metalsharp/tap/metalsharp@1.8.0
brew install --cask metalsharp/tap/metalsharp-fex@1.8.0
```

`brew search metalsharp/tap/metalsharp` lists the casks there are. A pinned version is the same app in
`/Applications` as the latest, so uninstall the cask you have first.

MetalSharp can update itself in the app. To stay on the pinned version, don't install the updates it offers.
`brew upgrade` leaves pinned versions alone.

## Uninstall

```bash
brew uninstall --cask metalsharp/tap/metalsharp
```

Use the name of the cask you installed. Uninstalling removes the application but intentionally preserves
user-owned MetalSharp data under `~/.metalsharp`.

## Mast

[Mast](https://github.com/metalsharp/mast) runs Windows programs and games on Macs with Apple silicon and macOS 15 or
later. It is in early development.

```bash
brew install --cask metalsharp/tap/mast
```

The cask takes the build for your Mac: the Apple silicon one on macOS 27 and later, the one for Rosetta 2 on macOS 15 and
26. It installs `Mast.app` in `/Applications` and the command `mast`. If you already have Mast from its disk image, add
`--adopt` to let Homebrew take it over.

Mast updates itself in the app. After an upgrade to macOS 27, `brew reinstall --cask metalsharp/tap/mast` changes to the
Apple silicon build.

`brew uninstall --cask metalsharp/tap/mast` keeps your games, saves and settings. With `--zap` the settings and the apps of
your games go to the Trash too; what is installed inside Mast stays in `~/Library/Application Support/Mast/Containers`.

## MetalCL

[MetalCL](https://github.com/metalsharp/MetalCL) is OpenCL 3.1 on Metal, in place of Apple's OpenCL 1.2, for Macs with
Apple silicon and macOS 15 or later. The formula installs its macOS package:

```bash
brew install metalsharp/tap/metalcl
metalcl-run PROGRAM
```

`metalcl-run` starts a program with MetalCL in place of Apple's OpenCL. For Wine and CrossOver, use the Wine packages
of the [MetalCL release](https://github.com/metalsharp/MetalCL/releases) instead.

## Maintenance

`Casks/metalsharp.rb`, `metalsharp-x86_64.rb` and `metalsharp-fex.rb` track the latest `metalsharp/MetalSharp`
GitHub release; `metalsharp@<version>.rb` and `metalsharp-fex@<version>.rb` pin one release. All of them are
written by `scripts/update-cask.py`, so change the templates there, not the casks. A scheduled workflow checks
release metadata every six hours. For a new release it rewrites the latest casks and adds that release's pinned
casks, then commits them after Homebrew style and audit validation.

To add pinned casks for releases by hand:

```bash
python3 scripts/update-cask.py --version 1.7.0 1.8.0
```

`python3 scripts/update-cask.py --check` fails if any cask's version or checksum doesn't match its release.

`Casks/mast.rb` tracks the latest `metalsharp/mast` release in the same workflow, and is written by
`scripts/update-mast.py`, with `--check` too.

`Formula/metalcl.rb` is updated by hand for each MetalCL release: its `url` and `sha256`, from the release's
`SHA256SUMS.txt`.
