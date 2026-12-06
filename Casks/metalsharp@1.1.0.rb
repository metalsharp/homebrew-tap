cask "metalsharp@1.1.0" do
  version "1.1.0"
  sha256 "8f355974071797138533538fe0d434dc125fb6cd7adef10da536bbc3c469c1cf"

  url "https://github.com/metalsharp/MetalSharp/releases/download/v#{version}/MetalSharp-#{version}-arm64.dmg"
  name "MetalSharp 1.1.0"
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
