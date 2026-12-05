cask "oppo-connect" do
  arch arm: "arm64", intel: "x64"

  version "17.100.15"
  sha256 arm:   "6b12e7c93660daf9e6d686463d642262fe9d4207a84475c4b1f47f79e0511a39",
         intel: "ff599c3a8a6eedba95864c826a36fd7d9c6335f15f35e3288364e30b9befc65e"

  download_url = if arch == "arm64"
    "https://pc-assistant-cn.allawnfs.com/uploads/web/dmg/2026/12/03/10/23/05/OppoConnect_17.100.15_arm64_domestic_261127224533_be6f75bad1.dmg"
  else
    "https://pc-assistant-cn.allawnfs.com/uploads/web/dmg/2026/12/03/10/23/44/OppoConnect_17.100.15_x64_domestic_261127224536_be6f75bad1.dmg"
  end
  url download_url,
      referer: "https://connect.oppo.com/"
  name "OPPO Connect"
  desc "Cross-device connectivity between OPPO devices and computers"
  homepage "https://connect.oppo.com/"

  livecheck do
    skip "The tap checks the signed OPPO download endpoint in its autobump workflow."
  end

  auto_updates true
  depends_on :macos

  app "O+Connect.app"

  uninstall launchctl:  [
              "com.oplus.dsp.core",
              "com.oplus.dsp.rc",
              "com.oplus.O+Connect.uninstall",
              "com.oplus.openclaw",
              "com.oplus.openclaw.dev",
            ],
            quit:       [
              "com.oplus.devicespace",
              "com.oplus.devicespace.remotehelper",
            ],
            login_item: "OPPO 互联",
            delete:     [
              "/Library/Application Support/O+ConnectRoot",
              "/Library/LaunchAgents/com.oplus.dsp.rc.plist",
              "/Library/LaunchAgents/com.oplus.openclaw.dev.plist",
              "/Library/LaunchAgents/com.oplus.openclaw.plist",
              "/Library/LaunchDaemons/com.oplus.dsp.core.plist",
              "/Library/LaunchDaemons/com.oplus.O+Connect.uninstall.plist",
            ]

  # Preserve the File Provider sync root, which may contain user files.
  zap delete: [
        "/Library/Application Support/O+Connect",
        "/Library/Logs/devicespace",
      ],
      trash:  [
        "~/Library/Application Scripts/com.oplus.devicespace.extension",
        "~/Library/Application Scripts/com.oplus.devicespace.remotehelper",
        "~/Library/Application Scripts/group.com.oplus.devicespace",
        "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/com.oplus.devicespace.sfl*",
        "~/Library/Application Support/devicespace",
        "~/Library/Application Support/FileProvider/com.oplus.devicespace.extension",
        "~/Library/Application Support/O+Connect",
        "~/Library/Caches/com.oplus.devicespace",
        "~/Library/Containers/com.oplus.devicespace.extension",
        "~/Library/Containers/O+Connect",
        "~/Library/Group Containers/group.com.oplus.devicespace",
        "~/Library/HTTPStorages/com.oplus.devicespace",
        "~/Library/Logs/devicespace",
        "~/Library/Logs/devicespace-daemon",
        "~/Library/Logs/O+Connect",
        "~/Library/Preferences/com.oplus.devicespace.plist",
        "~/Library/Saved Application State/com.oplus.devicespace.savedState",
      ]
end
