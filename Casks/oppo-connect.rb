cask "oppo-connect" do
  arch arm: "arm64", intel: "x64"

  version "17.100.20"
  sha256 arm:   "3f0ac3fdbe5eaef5ff40d5d62a6c461382381f2ffeec5b7697cad82284e63959",
         intel: "9a36ffa93cab26b4318c1cef49dcb4ca64926b90393d06bfee47d1afeb6cce62"

  download_url = if arch == "arm64"
    "https://pc-assistant-cn.allawnfs.com/uploads/web/dmg/2026/12/31/18/41/54/OppoConnect_17.100.20_arm64_domestic_261229114448_24883f8a38.dmg"
  else
    "https://pc-assistant-cn.allawnfs.com/uploads/web/dmg/2026/12/31/18/41/21/OppoConnect_17.100.20_x64_domestic_261229114505_24883f8a38.dmg"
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
