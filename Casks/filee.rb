cask "filee" do
  arch arm: "arm64", intel: "x64"

  version "2.7.0"
  sha256 arm:   "19361b0228d042493d4ce1b17d601942642e517937c585753b4f0cc90256ef5d",
         intel: "8c829b70933e6eb13bb4d2377d5a9280f262786289ebe227d01fc75dac7fdc91"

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
