cask "hongguo-open-player" do
  arch arm: "arm64", intel: "x64"

  version "1.19.0"
  sha256 arm:   "6603f57e8e128ff4066f599d0d656a08a1e913c40811ea7a4837ef7d0786fc19",
         intel: "835a042d4f1394ccd068209f27f38d2823d8767c39fc22d1925413018ee424fd"

  url "https://github.com/zfdang/hongguo-open-player/releases/download/v#{version}/hongguo-open-player-#{version}-mac-#{arch}.dmg"
  name "Hongguo Open Player"
  name "红果开源播放器"
  desc "Open-source desktop player for Hongguo short dramas"
  homepage "https://github.com/zfdang/hongguo-open-player"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "红果开源播放器.app"

  uninstall quit: "com.zfdang.hongguo.openplayer"

  zap trash: [
    "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/com.zfdang.hongguo.openplayer.sfl*",
    "~/Library/Application Support/hongguo-open-player",
    "~/Library/Caches/com.zfdang.hongguo.openplayer",
    "~/Library/HTTPStorages/com.zfdang.hongguo.openplayer",
    "~/Library/HTTPStorages/com.zfdang.hongguo.openplayer.binarycookies",
    "~/Library/Preferences/com.zfdang.hongguo.openplayer.plist",
    "~/Library/Saved Application State/com.zfdang.hongguo.openplayer.savedState",
  ]

  caveats <<~EOS
    Hongguo Open Player macOS builds are not signed or notarized.
    macOS may report the app as damaged on first launch; see the upstream
    README at #{homepage} for macOS launch instructions.
  EOS
end
