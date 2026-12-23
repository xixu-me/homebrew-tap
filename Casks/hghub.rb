cask "hghub" do
  arch arm: "arm64", intel: "x64"

  version "1.3.1"
  sha256 arm:   "a623f2ea53ae72e762f75f7338aacc59a2d8ff782b1895152b3c8de21d395083",
         intel: "2553afe8dac9b477d7b5fe56a54a11521c7de4ea5055a377b2a87515a94b37b7"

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
