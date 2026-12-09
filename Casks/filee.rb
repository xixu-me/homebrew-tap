cask "filee" do
  arch arm: "arm64", intel: "x64"

  version "2.6.0"
  sha256 arm:   "a017208b7f474d15f14e8f5a2fd505cc7dd8ffd82ab9fda40bc7b083dc3bde8a",
         intel: "3450c05c9e8e23a0a205bdab27a245f13461df80378b84ea531365c37e5c824b"

  url "https://github.com/KnifeLemon/Filee/releases/download/v#{version}/Filee-#{version}-osx-#{arch}.dmg"
  name "Filee"
  desc "Offline drag-and-drop file converter"
  homepage "https://filee.sh/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "Filee.app"
  binary "#{appdir}/Filee.app/Contents/MacOS/filee-cli", target: "filee"

  uninstall launchctl: "com.filee.app",
            quit:      "com.filee.app",
            signal:    ["TERM", "com.filee.app"],
            delete:    "~/Library/LaunchAgents/com.filee.app.plist"

  zap trash: [
    "~/.cache/filee",
    "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/com.filee.app.sfl*",
    "~/Library/Application Support/CrashReporter/Filee_*.plist",
    "~/Library/Application Support/Filee",
    "~/Library/Caches/com.filee.app",
    "~/Library/Caches/Filee",
    "~/Library/HTTPStorages/com.filee.app",
    "~/Library/Preferences/com.filee.app.plist",
    "~/Library/Saved Application State/com.filee.app.savedState",
    "~/Library/Services/Filee.workflow",
  ]

  caveats <<~EOS
    Filee macOS builds are ad-hoc signed and not notarized.
    macOS Gatekeeper may block it on first launch; allow it in
    System Settings -> Privacy & Security.
  EOS
end
