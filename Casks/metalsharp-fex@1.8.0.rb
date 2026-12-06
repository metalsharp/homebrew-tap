cask "metalsharp-fex@1.8.0" do
  version "1.8.0"
  sha256 "516e3634e1fb4e07d949a22eee5188466c42c56b46c35c328196daaeb53531b8"

  url "https://github.com/metalsharp/MetalSharp/releases/download/v#{version}/MetalSharp-#{version}-arm64-FEX.dmg"
  name "MetalSharp 1.8.0 FEX"
  desc "Run Windows games through Wine with FEX and Metal translation"
  homepage "https://github.com/metalsharp/MetalSharp"

  livecheck do
    skip "Pinned to one MetalSharp release"
  end

  auto_updates true
  conflicts_with cask: [
    "metalsharp",
    "metalsharp-fex",
    "metalsharp-x86_64",
  ]
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "MetalSharp.app"
end
