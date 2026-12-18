cask "okvideo" do
  version "0.9.5"
  sha256 "4c2c01d228355379ac9c036a98ad44df5b5c3e9218ca01e5381da4a29a4b8658"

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
