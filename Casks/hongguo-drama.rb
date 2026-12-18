cask "hongguo-drama" do
  arch arm: "arm64", intel: "x64"

  version "9.9.6"
  sha256 arm:   "6f440ee86981490078dd07fac25278940daefbf44255b47625c0293f06fba5b5",
         intel: "40418208c0b06ad99c452b7776cb55ef4fa2a76f5598073b1c9ebff8ef9a054f"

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
