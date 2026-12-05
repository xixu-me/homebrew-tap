cask "openzip" do
  version "1.1.0"
  sha256 "18ead39e67af734cb9d5e37963d8fbd0ffd69bd1e2698ae40f7ba98b0b627bd5"

  url "https://github.com/burakgon/openzip-mac/releases/download/v#{version}/OpenZip.dmg"
  name "OpenZip"
  desc "Archive manager to browse, modify, and create archives"
  homepage "https://burakgon.github.io/openzip-mac/"

  livecheck do
    url "https://github.com/burakgon/openzip-mac/releases/latest/download/appcast.xml"
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on macos: :tahoe

  app "OpenZip.app"

  uninstall quit: "com.burakgon.OpenZip"

  zap trash: [
    "~/Library/Application Scripts/com.burakgon.OpenZip.FinderSync",
    "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/com.burakgon.openzip.sfl*",
    "~/Library/Application Support/OpenZip",
    "~/Library/Caches/com.burakgon.OpenZip",
    "~/Library/Containers/com.burakgon.OpenZip.FinderSync",
    "~/Library/HTTPStorages/com.burakgon.OpenZip",
    "~/Library/HTTPStorages/com.burakgon.OpenZip.binarycookies",
    "~/Library/Preferences/com.burakgon.OpenZip.plist",
    "~/Library/Saved Application State/com.burakgon.OpenZip.savedState",
    "~/Library/WebKit/com.burakgon.OpenZip",
  ]
end
