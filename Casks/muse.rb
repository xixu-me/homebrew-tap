require_relative "../lib/muse_download_strategy" unless defined?(MuseDownloadStrategy)

cask "muse" do
  version "15.1"
  sha256 :no_check

  url "https://www.facebook.com/endo/release/appcast.xml?channel=production",
      using: MuseDownloadStrategy
  name "Muse"
  desc "AI assistant for managing tasks, projects, and long-term goals"
  homepage "https://muse.ai/"

  livecheck do
    url :url
    strategy :sparkle, &:short_version
  end

  auto_updates true
  depends_on macos: :sequoia

  app "Muse.app"

  uninstall launchctl: [
              "com.meta.endo.lockeduse.guardian",
              "com.meta.endo.lockeduse.installer",
            ],
            quit:      "com.meta.endo"

  zap delete: "/Library/Application Support/com.meta.endo.locked-use",
      trash:  [
        "~/Library/Application Support/com.meta.endo",
        "~/Library/Application Support/com.meta.prototypes.endo.native-saved-account",
        "~/Library/Application Support/com.meta.prototypes.endo.tokens",
        "~/Library/Application Support/Hatch",
        "~/Library/Application Support/Muse",
        "~/Library/Caches/com.meta.endo",
        "~/Library/Caches/hatch-image-thumbnail-cache",
        "~/Library/HTTPStorages/com.meta.endo",
        "~/Library/HTTPStorages/com.meta.endo.binarycookies",
        "~/Library/Preferences/com.meta.endo.plist",
        "~/Library/Saved Application State/com.meta.endo.savedState",
        "~/Library/WebKit/com.meta.endo",
      ]
end
