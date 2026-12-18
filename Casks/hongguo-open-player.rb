cask "hongguo-open-player" do
  arch arm: "arm64", intel: "x64"

  version "1.15.12"
  sha256 arm:   "66a4bc8a36eba4f30438d86d489178ced128b761cd08f5486ac9507ca686756e",
         intel: "98f6f01a3c37fb64f282d53b072571c3745b2d6126dd3c75453c19153a3c7949"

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
