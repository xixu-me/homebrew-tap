cask "hongguo-drama" do
  arch arm: "arm64", intel: "x64"

  version "9.5"
  sha256 arm:   "7fb6e0555e646c3ae74af5906a44124e488d358ede00a97a7f7a2b050d8cf174",
         intel: "fdafa35cf4b3d2713654d9c6648f524aca794adf0301cb3cf339a829e02ad9cb"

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
    System Settings -> Privacy & Security.
  EOS
end
