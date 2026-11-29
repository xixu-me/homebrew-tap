cask "oppo-connect" do
  arch arm: "arm64", intel: "x64"

  version "17.100.11"
  sha256 arm:   "2f8477748b4033ce4153af726586134678ba1c024f78acdff7f05c43049bba30",
         intel: "ec91ba7298ebc1144083d49dff8322754a6f4537fbff50c2fa8f8d88bff6d98f"

  download_url = if arch == "arm64"
    "https://pc-assistant-cn.allawnfs.com/uploads/web/dmg/2026/11/20/18/28/56/OppoConnect_17.100.11_arm64_domestic_261119143538_b8700cc065.dmg"
  else
    "https://pc-assistant-cn.allawnfs.com/uploads/web/dmg/2026/11/20/18/29/33/OppoConnect_17.100.11_x64_domestic_261119143540_b8700cc065.dmg"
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
            quit:       ["com.oplus.devicespace", "com.oplus.devicespace.remotehelper"],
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
  zap script: {
        executable: "/bin/rm",
        args:       [
          "-rf",
          "--",
          "/Library/Application Support/O+Connect",
          "/Library/Logs/devicespace",
        ],
        sudo:       true,
      },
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
