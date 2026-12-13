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

  version "1.12.0"

  if fex
    sha256 "76caee7ac33d0f508035b0651710beabaf33cb1edba530b2c1e3498021dd9636"
  else
    sha256 "0b21834ea1c89eb0501db5b4f787be5c0609b418f45d8faca9947eeba6b70af3"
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
