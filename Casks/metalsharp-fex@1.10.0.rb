cask "metalsharp-fex@1.10.0" do
  version "1.10.0"
  sha256 "aade59ffa43ffc5ccb155e92303fc64874b755bf7ce89af4730ae5a9a73f75ee"

  url "https://github.com/metalsharp/MetalSharp/releases/download/v#{version}/MetalSharp-#{version}-arm64-FEX.dmg"
  name "MetalSharp 1.10.0 FEX"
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
