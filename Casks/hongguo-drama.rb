cask "hongguo-drama" do
  arch arm: "arm64", intel: "x64"

  version "10.0.3"
  sha256 arm:   "d4d286f315ff348161e74511143e176fc566840a6d6a58d82a60b5f2c5f28839",
         intel: "9289e6f6ec9feacb1b7b47c812602175d84fe3216421df14946731eccd2e3fe5"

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
