cask "spool" do
  version "1.9.0"
  sha256 "2c99503a5170704401cfb78c812832bf473e3abaf6240416e96605026321792e"

  url "https://github.com/emoonadev/Spool/releases/download/v#{version}/Spool-#{version}.dmg"
  name "Spool"
  desc "Native SwiftUI YouTube Music and YouTube client"
  homepage "https://github.com/emoonadev/Spool"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :tahoe

  app "Spool.app"

  uninstall quit: "dev.emoona.kaset.mac"

  zap trash: [
        "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/dev.emoona.kaset.mac.sfl*",
        "~/Library/Application Support/CrashReporter/Spool_*.plist",
        "~/Library/Application Support/dev.emoona.kaset.mac",
        "~/Library/Caches/Artwork",
        "~/Library/Caches/dev.emoona.kaset.mac",
        "~/Library/HTTPStorages/dev.emoona.kaset.mac",
        "~/Library/HTTPStorages/dev.emoona.kaset.mac.binarycookies",
        "~/Library/Logs/Kaset/spike-log.txt",
        "~/Library/Preferences/dev.emoona.kaset.mac.plist",
        "~/Library/Saved Application State/dev.emoona.kaset.mac.savedState",
        "~/Library/WebKit/dev.emoona.kaset.mac",
      ],
      rmdir: "~/Library/Logs/Kaset"

  caveats <<~EOS
    Spool macOS releases may be ad-hoc signed and not notarized.
    macOS Gatekeeper may block it on first launch; allow it in
    System Settings -> Privacy & Security, or see the upstream README at
    #{homepage}#download for launch instructions.
  EOS
end
