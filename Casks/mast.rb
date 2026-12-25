cask "mast" do
  version "1.0.0"

  on_tahoe :or_older do
    sha256 "81a13705e8c183418e80e6022cdedd1aadc375263a348a36985ed47825ee58ff"

    url "https://github.com/metalsharp/mast/releases/download/v#{version}/Mast-#{version}-x86_64.dmg"

    caveats do
      requires_rosetta
    end
  end
  on_golden_gate :or_newer do
    sha256 "5ff6623dd8c93d78eae41b2927006786a0345f917fe2b73e1a7e685d038386c0"

    url "https://github.com/metalsharp/mast/releases/download/v#{version}/Mast-#{version}-arm64.dmg"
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
  binary "#{appdir}/Mast.app/Contents/Frameworks/mast.framework/Helpers/mast"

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
