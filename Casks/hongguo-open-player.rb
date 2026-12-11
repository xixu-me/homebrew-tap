cask "hongguo-open-player" do
  arch arm: "arm64", intel: "x64"

  version "1.15.4"
  sha256 arm:   "6f692b1e40ae5750d8d372797d663daef6c04b6c49c2a131721359159eccb2cd",
         intel: "76ca9d6eff1ac082e589f41be037f85c7eb2a4543199f8c31d83b81f23ecfd08"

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
