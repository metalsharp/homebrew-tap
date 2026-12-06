cask "metalsharp@1.3.0" do
  version "1.3.0"
  sha256 "bcdcae80c167f76b386931a64659936e991b49b22fb2fb340da501486df5a3f1"

  url "https://github.com/metalsharp/MetalSharp/releases/download/v#{version}/MetalSharp-#{version}-arm64.dmg"
  name "MetalSharp 1.3.0"
  desc "Run Windows games through Wine and Metal translation"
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
