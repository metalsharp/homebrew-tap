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

  version "1.10.0"

  if fex
    sha256 "aade59ffa43ffc5ccb155e92303fc64874b755bf7ce89af4730ae5a9a73f75ee"
  else
    sha256 "d23c1e98ea5f1a678f4cd6ddf533909525f75a011a74594eeb2a00ef1f42d18d"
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
