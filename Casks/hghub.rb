cask "hghub" do
  arch arm: "arm64", intel: "x64"

  version "1.3.0"
  sha256 arm:   "e266c960afcd13599ffe0b3281b29bb13aa55e2f8e38ebd2e878f359d830a80a",
         intel: "b0180c902337c06d8ca13a11a1553c6f314c5643ff83b6212ef971be22488e02"

  url "https://github.com/Kepler16f/HGhub/releases/download/v#{version}/HGhub_#{version}_#{arch}.dmg"
  name "HGhub"
  desc "Cross-platform desktop client for Huangguo short dramas"
  homepage "https://github.com/Kepler16f/HGhub"

  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  auto_updates true
  depends_on :macos

  app "HGhub.app"

  uninstall quit: "com.hghub.huangguo"

  zap trash: [
    "~/Library/Application Support/com.hghub.huangguo",
    "~/Library/Application Support/CrashReporter/huangguo-client_*.plist",
    "~/Library/Caches/com.hghub.huangguo",
    "~/Library/HTTPStorages/com.hghub.huangguo",
    "~/Library/HTTPStorages/com.hghub.huangguo.binarycookies",
    "~/Library/Preferences/com.hghub.huangguo.plist",
    "~/Library/Saved Application State/com.hghub.huangguo.savedState",
    "~/Library/WebKit/com.hghub.huangguo",
  ]

  caveats <<~EOS
    HGhub macOS builds are ad-hoc signed and not notarized.
    macOS Gatekeeper may block it on first launch; allow it in
    System Settings -> Privacy & Security.
  EOS
end
