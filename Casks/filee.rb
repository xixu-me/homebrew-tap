cask "filee" do
  arch arm: "arm64", intel: "x64"

  version "2.8.0"
  sha256 arm:   "dd6c801ce5b0438bc1587a2689295979b4339b0cb1e38f6dcc9fcc4551ed38ca",
         intel: "79d35717fa3292a937af95711ae651abaeb04f078b17e5e8d1ab1641e8154e12"

  url "https://github.com/KnifeLemon/Filee/releases/download/v#{version}/Filee-#{version}-osx-#{arch}.dmg"
  name "Filee"
  desc "Offline drag-and-drop file converter"
  homepage "https://github.com/KnifeLemon/Filee"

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
    System Settings → Privacy & Security.
  EOS
end
