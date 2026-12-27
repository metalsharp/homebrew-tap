cask "mast" do
  version "1.0.3"

  on_tahoe :or_older do
    sha256 "cbe81e38d92387afab327f802362ae8d6b7ee0553a68fb71090ebcf682cb4b73"

    url "https://github.com/metalsharp/mast/releases/download/v#{version}/Mast-#{version}-x86_64.dmg"

    caveats do
      requires_rosetta
    end
  end
  on_golden_gate :or_newer do
    sha256 "aa4df7498e8260d8a6243b425766b8ca1d6c63b2e152ef4aac6cb9cff35e55b5"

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
