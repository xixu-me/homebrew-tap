cask "hongguo-drama" do
  arch arm: "arm64", intel: "x64"

  version "10.0.2"
  sha256 arm:   "8f6967c991be1d027be6eea0cfb031d264165ffe5a3896ac8db3960b6f386571",
         intel: "f8aaae28759c896179c3b320d13d596c2ad78d28205d50cde36e36659ff08df5"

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
