cask "flclash" do
  arch arm: "arm64", intel: "amd64"

  version "0.9.6"
  sha256 arm:   "ca57f25f2f24f5c5a1891951204a7ab1b41c4676b831ddeda8e8d27f0aa1a899",
         intel: "f7bd5b07b863c750656603ec85830f3a8d0389a779de2c5bdbaf4152b3cce408"

  url "https://github.com/concord-net/FlClash/releases/download/v#{version}/FlClash-#{version}-macos-#{arch}.dmg"
  name "FlClash"
  desc "Multi-platform proxy client based on the Concord core"
  homepage "https://concord-net.github.io/FlClash/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :monterey

  app "FlClash.app"

  uninstall quit: "com.follow.clash"

  zap trash: [
    "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/com.follow.clash.sfl*",
    "~/Library/Application Support/com.follow.clash",
    "~/Library/Application Support/CrashReporter/FlClash_*.plist",
    "~/Library/Application Support/CrashReporter/FlClashCore_*.plist",
    "~/Library/Caches/com.follow.clash",
    "~/Library/HTTPStorages/com.follow.clash",
    "~/Library/HTTPStorages/com.follow.clash.binarycookies",
    "~/Library/Preferences/com.follow.clash.plist",
    "~/Library/Saved Application State/com.follow.clash.savedState",
  ]

  caveats <<~EOS
    FlClash macOS builds are ad-hoc signed and not notarized.
    macOS Gatekeeper may block it on first launch; allow it in
    System Settings -> Privacy & Security, or see the upstream README at
    https://github.com/concord-net/FlClash#download for launch instructions.
  EOS
end
