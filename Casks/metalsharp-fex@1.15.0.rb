cask "metalsharp-fex@1.15.0" do
  version "1.15.0"
  sha256 "7f4aa8d406731059fe92dc6c3f0bec52fa6f97dba93a6c6a70fcf0ca8daf97ea"

  url "https://github.com/metalsharp/MetalSharp/releases/download/v#{version}/MetalSharp-#{version}-arm64-FEX.dmg"
  name "MetalSharp 1.15.0 FEX"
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
