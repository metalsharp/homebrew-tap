# MetalSharp Homebrew Tap

Official Homebrew cask for [MetalSharp](https://github.com/metalsharp/MetalSharp), a macOS application for running Windows games through Wine and Metal translation.

## Install

```bash
brew install --cask metalsharp/tap/metalsharp
```

Homebrew will add this tap automatically and install `MetalSharp.app` in `/Applications`.
MetalSharp releases are signed with a Developer ID and notarized by Apple, so the cask
installs the app exactly as released.

## Install a specific version

Each release from 1.0.0 on has its own cask, `metalsharp@<version>`:

```bash
brew install --cask metalsharp/tap/metalsharp@1.8.0
```

`brew search metalsharp/tap/metalsharp@` lists the versions there are. A pinned version and the
latest (`metalsharp`) are the same app in `/Applications`, so install one or the other: to switch,
uninstall the one you have first.

```bash
brew uninstall --cask metalsharp/tap/metalsharp
brew install --cask metalsharp/tap/metalsharp@1.8.0
```

MetalSharp can update itself in the app. To stay on the pinned version, don't install the updates
it offers. `brew upgrade` leaves pinned versions alone.

## Upgrade

```bash
brew upgrade --cask --greedy metalsharp/tap/metalsharp
```

MetalSharp also updates itself in the app. Because of that, Homebrew skips it in a plain
`brew upgrade` unless `--greedy` is passed.

## Uninstall

```bash
brew uninstall --cask metalsharp/tap/metalsharp
```

Uninstalling the cask removes the application but intentionally preserves user-owned MetalSharp data under `~/.metalsharp`.

## Maintenance

`Casks/metalsharp.rb` tracks the latest `metalsharp/MetalSharp` GitHub release, and `Casks/metalsharp@<version>.rb`
pins one release. A scheduled workflow checks release metadata every six hours. For a new release it updates
`metalsharp.rb` and adds that release's pinned cask, then commits both after Homebrew style and audit validation.

To add pinned casks for releases by hand:

```bash
python3 scripts/update-cask.py --version 1.7.0 1.8.0
```

`python3 scripts/update-cask.py --check` fails if any cask's version or checksum doesn't match its release.
