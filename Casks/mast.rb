cask "mast" do
  version "1.0.1"

  on_tahoe :or_older do
    sha256 "115e10840442f0ef284d839e2fd4f7fd55e4952a20c741d3871abe3bafd02ec9"

    url "https://github.com/metalsharp/mast/releases/download/v#{version}/Mast-#{version}-x86_64.dmg"

    caveats do
      requires_rosetta
    end
  end
  on_golden_gate :or_newer do
    sha256 "37b82fa2d2994a9a92926b8e0e585a450b323c1d56b2781814eead4084960f08"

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
