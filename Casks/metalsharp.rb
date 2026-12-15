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

  version "1.13.0"

  if fex
    sha256 "90c59d7e16c1465c058b99ca3fd5b8fab3a47eb4a4f719bc26e7d48fc0dfde5b"
  else
    sha256 "a2d23eece0129deb379e2e9e18e54264f6fe9fee6ca2adbf09b9928194d57136"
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
