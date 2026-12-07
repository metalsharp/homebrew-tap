cask "metalsharp-fex@1.11.0" do
  version "1.11.0"
  sha256 "33b75ff88975d16b7cef62f4a80bb5005ade7ee6c96f848d4b9a14a398119af2"

  url "https://github.com/metalsharp/MetalSharp/releases/download/v#{version}/MetalSharp-#{version}-arm64-FEX.dmg"
  name "MetalSharp 1.11.0 FEX"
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
