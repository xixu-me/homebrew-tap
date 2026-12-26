cask "hongguo-drama" do
  arch arm: "arm64", intel: "x64"

  version "10.4.7"
  sha256 arm:   "48a680b59fbd9b2b89d2792a28e974b67cd8b5239c02c68489fb07dca5f0f7b3",
         intel: "71b30359c46172c54faa1f2013bca0d7c33f78bf5eab43e707633af64bac1e2c"

  url "https://github.com/jackotom/hongguo-drama/releases/download/v#{version}/Hongguo-#{version}-mac-#{arch}.dmg"
  name "Hongguo Drama"
  name "红果短剧"
  desc "Desktop client for browsing, streaming, and downloading short dramas"
  homepage "https://github.com/jackotom/hongguo-drama"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "红果短剧.app"

  uninstall quit: "io.github.jackotom.hongguo-drama-mac"

  zap trash: [
    "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/io.github.jackotom.hongguo-drama-mac.sfl*",
    "~/Library/Application Support/hongguo-downloader",
    "~/Library/Caches/hongguo-downloader-updater",
    "~/Library/Caches/io.github.jackotom.hongguo-drama-mac",
    "~/Library/Caches/io.github.jackotom.hongguo-drama-mac.ShipIt",
    "~/Library/HTTPStorages/io.github.jackotom.hongguo-drama-mac",
    "~/Library/HTTPStorages/io.github.jackotom.hongguo-drama-mac.binarycookies",
    "~/Library/Logs/hongguo-downloader",
    "~/Library/Preferences/io.github.jackotom.hongguo-drama-mac.plist",
    "~/Library/Saved Application State/io.github.jackotom.hongguo-drama-mac.savedState",
  ]

  caveats <<~EOS
    Hongguo Drama macOS builds are ad-hoc signed and not notarized.
    macOS Gatekeeper may block it on first launch; allow it in
    System Settings → Privacy & Security.
  EOS
end
