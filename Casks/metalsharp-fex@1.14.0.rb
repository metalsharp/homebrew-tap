cask "metalsharp-fex@1.14.0" do
  version "1.14.0"
  sha256 "8542e2d322a3c8b24686ec3159559eee67c4074ec939b4a6a6cd29011d3b1116"

  url "https://github.com/metalsharp/MetalSharp/releases/download/v#{version}/MetalSharp-#{version}-arm64-FEX.dmg"
  name "MetalSharp 1.14.0 FEX"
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
