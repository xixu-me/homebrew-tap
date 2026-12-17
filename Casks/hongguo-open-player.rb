cask "hongguo-open-player" do
  arch arm: "arm64", intel: "x64"

  version "1.15.10"
  sha256 arm:   "8ff620ef7e4ed2be790ea8438f6dcbfd98b718324bee91722ff7cb1c47697bec",
         intel: "82c362111db81fec71e496c438e0da25169bc07061f1d04774bd9cdbde943184"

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
