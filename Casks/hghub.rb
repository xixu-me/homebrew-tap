cask "hghub" do
  arch arm: "arm64", intel: "x64"

  version "1.2.3"
  sha256 arm:   "c0035ca9c78bc969a512f5c28de5e5425f1e04fbbac5cdf39780668424d3a2f2",
         intel: "666f2461995805975057fe44c5986ce533ea46754cea6dd65e0275360b821db9"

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
