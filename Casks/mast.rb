cask "mast" do
  version "1.0.40"

  on_tahoe :or_older do
    sha256 "5744f629e6dc4fd896a7dea65276f026935cb0554ef69992b62f501658d1f5a9"

    url "https://github.com/metalsharp/mast/releases/download/v#{version}/Mast-#{version}-x86_64.dmg"

    caveats do
      requires_rosetta
    end
  end
  on_golden_gate :or_newer do
    sha256 "6f38665042bd09b063748e455d3963772c8428b764c1df535f3b010c5976e511"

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
