cask "hongguo-open-player" do
  arch arm: "arm64", intel: "x64"

  version "1.15.7"
  sha256 arm:   "873d9f3b48c32a03cf4fc2dfcf26906313add37bb3dbef1cc73e375fff5692ac",
         intel: "f0cb43ba52ba5d2d0691943a4755b48f29c52d85626c51ce075382e3c74c6c2f"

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
