cask "metalsharp-x86_64" do
  version "1.10.0"
  sha256 "d23c1e98ea5f1a678f4cd6ddf533909525f75a011a74594eeb2a00ef1f42d18d"

  url "https://github.com/metalsharp/MetalSharp/releases/download/v#{version}/MetalSharp-#{version}-arm64.dmg"
  name "MetalSharp x86_64"
  desc "Run Windows games through Wine and Metal translation"
  homepage "https://github.com/metalsharp/MetalSharp"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  conflicts_with cask: [
    "metalsharp",
    "metalsharp-fex",
  ]
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "MetalSharp.app"
end
