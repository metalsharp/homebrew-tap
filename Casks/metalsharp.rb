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

  version "1.11.0"

  if fex
    sha256 "33b75ff88975d16b7cef62f4a80bb5005ade7ee6c96f848d4b9a14a398119af2"
  else
    sha256 "8e6beece0529cf67c5a118259680da2dbc39b9ea1f56ac295f189ea27e884b42"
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
