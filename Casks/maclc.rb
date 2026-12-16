cask "maclc" do
  version "2.6"
  sha256 "a3adc40b7cbc3b350d8d4087baf7a04e9597b9c064fdc1e971b2721dae8d13fb"

  url "https://github.com/OZBM/MacLC/releases/download/#{version}/maclc-#{version}.dmg"
  name "MacLC"
  desc "Video player with HDR, GPU upscaling, and frame interpolation"
  homepage "https://www.hazenstudio.com/maclc/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :golden_gate

  app "MacLC.app"
  command_wrapper "maclc",
                  executable: "#{appdir}/MacLC.app/Contents/MacOS/MacLC"

  uninstall quit: "org.maclc.MacLC"

  zap trash: [
    "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/org.maclc.maclc.sfl*",
    "~/Library/Application Support/CrashReporter/MacLC_*.plist",
    "~/Library/Application Support/MacLC",
    "~/Library/Application Support/org.maclc.MacLC",
    "~/Library/Caches/MacLC",
    "~/Library/Caches/org.maclc.MacLC",
    "~/Library/HTTPStorages/org.maclc.MacLC",
    "~/Library/HTTPStorages/org.maclc.MacLC.binarycookies",
    "~/Library/Logs/MacLC",
    "~/Library/Preferences/org.maclc.MacLC",
    "~/Library/Preferences/org.maclc.MacLC.plist",
    "~/Library/Saved Application State/org.maclc.MacLC.savedState",
    "~/Library/WebKit/org.maclc.MacLC",
  ]

  caveats <<~EOS
    MacLC macOS builds are ad-hoc signed and not notarized.
    macOS Gatekeeper may block it on first launch; allow it in
    System Settings -> Privacy & Security, or see the upstream README at
    https://github.com/OZBM/MacLC#install for launch instructions.

    YouTube and web video playback requires yt-dlp (`brew install yt-dlp`).
  EOS
end
