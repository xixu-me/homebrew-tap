cask "okvideo" do
  version "0.9.4"
  sha256 "2d2ffd84375495c3ce9af815dae2f768b0ea50ece7247ea99b48af9cf4c80813"

  url "https://github.com/yaolin-dev/OKVideoMac/releases/download/v#{version}/OKVideoMac-#{version}.dmg"
  name "OKVideoMac"
  desc "Native IPTV and VOD media player with libmpv playback"
  homepage "https://github.com/yaolin-dev/OKVideoMac"

  livecheck do
    url "https://github.com/yaolin-dev/OKVideoMac/releases/latest/download/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :monterey

  app "OKVideoMac.app"

  uninstall quit: "com.okvideomac.OKVideoMac"

  zap trash: [
    "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/com.okvideomac.okvideomac.sfl*",
    "~/Library/Application Support/CrashReporter/OKVideoMac_*.plist",
    "~/Library/Application Support/OKVideoMac",
    "~/Library/Caches/com.okvideomac",
    "~/Library/Caches/com.okvideomac.OKVideoMac",
    "~/Library/Caches/OKVideoMac",
    "~/Library/HTTPStorages/com.okvideomac.OKVideoMac",
    "~/Library/HTTPStorages/com.okvideomac.OKVideoMac.binarycookies",
    "~/Library/Preferences/com.okvideomac.OKVideoMac.playback-audio.plist",
    "~/Library/Preferences/com.okvideomac.OKVideoMac.plist",
    "~/Library/Saved Application State/com.okvideomac.OKVideoMac.savedState",
    "~/Library/WebKit/com.okvideomac.OKVideoMac",
  ]
end
