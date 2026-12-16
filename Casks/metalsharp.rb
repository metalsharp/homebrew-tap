cask "metalsharp" do
  metalsharp_home = "#{Dir.home}/.metalsharp"
  fex_runtime = File.directory?("#{metalsharp_home}/runtime/MetalSharp-Wine.app")
  x86_64_runtime = File.directory?("#{metalsharp_home}/runtime/MetalSharp-Wine-x86_64.app")
  active_runtime = "#{metalsharp_home}/config/active-runtime"
  fex = case ENV.fetch("HOMEBREW_METALSHARP_BUILD", "").downcase
  when "fex" then true
  when "x86_64" then false
  else
    if fex_runtime && x86_64_runtime
      File.file?(active_runtime) && File.read(active_runtime).strip == "fex"
    else
      fex_runtime
    end
  end

  asset = fex ? "arm64-FEX" : "arm64"

  version "1.14.0"

  if fex
    sha256 "8542e2d322a3c8b24686ec3159559eee67c4074ec939b4a6a6cd29011d3b1116"
  else
    sha256 "c8979123de3718a517c1459c28c6d6bde73cf3f17e40f8d51a7e3abb27c02712"
  end

  url "https://github.com/metalsharp/MetalSharp/releases/download/v#{version}/MetalSharp-#{version}-#{asset}.dmg"
  name "MetalSharp"
  desc "Run Windows games through Wine and Metal translation"
  homepage "https://github.com/metalsharp/MetalSharp"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  conflicts_with cask: [
    "metalsharp-fex",
    "metalsharp-x86_64",
  ]
  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "MetalSharp.app"
end
