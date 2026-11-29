cask "chatterfly" do
  version "1.0.14.13637"
  sha256 "23a1bb21f200894a3323b5b0aadcd0e6e50d1452051a4c7b91e51334d8e7eb34"

  url "https://chatterfly.gtimg.com/fe/pkg/2026112800/Chatterfly_V#{version}.zip"
  name "Chatterfly"
  desc "AI voice input assistant"
  homepage "https://chatterfly.tencent.com/"

  livecheck do
    skip "The tap checks the official Chatterfly download manifest in its autobump workflow."
  end

  auto_updates true
  depends_on macos: :monterey
  container nested: "Chatterfly_V#{version}.app/Contents/Resources/ChatterFly.zip"

  input_method "Chatterfly.app", target: "/Library/Input Methods/Chatterfly.app"
  # Keep the vendor agents in the system scope because their programs run from
  # /Library/Input Methods/Chatterfly.app.
  artifact "com.tencent.ChatterflyServices.plist",
           target: "/Library/LaunchAgents/com.tencent.ChatterflyServices.plist"
  artifact "com.tencent.ChatterflyTaskManager.plist",
           target: "/Library/LaunchAgents/com.tencent.ChatterflyTaskManager.plist"

  postflight_steps do
    set_permissions [
      "/Library/LaunchAgents/com.tencent.ChatterflyServices.plist",
      "/Library/LaunchAgents/com.tencent.ChatterflyTaskManager.plist",
    ], "0644", recursive: false
    set_ownership [
      "/Library/LaunchAgents/com.tencent.ChatterflyServices.plist",
      "/Library/LaunchAgents/com.tencent.ChatterflyTaskManager.plist",
    ], user: "root", group: "wheel", recursive: false
  end

  uninstall launchctl: [
              "com.tencent.ChatterflyServices",
              "com.tencent.ChatterflyTaskManager",
            ],
            delete:    [
              "/Library/LaunchAgents/com.tencent.ChatterflyServices.plist",
              "/Library/LaunchAgents/com.tencent.ChatterflyTaskManager.plist",
              "~/Library/LaunchAgents/com.tencent.ChatterflyTaskManager.plist",
            ]

  zap delete: [
        "/tmp/imeInstallerSuccess.log",
        "/tmp/imeInstll.log",
      ],
      trash:  [
        "~/Library/Application Support/Chatterfly",
        "~/Library/Caches/com.tencent.inputmethod.chatterfly",
        "~/Library/Caches/com.tencent.yuanbao.installType",
        "~/Library/HTTPStorages/com.tencent.inputmethod.chatterfly",
        "~/Library/Logs/Chatterfly",
        "~/Library/Preferences/com.tencent.Chatterfly.plist",
        "~/Library/Preferences/com.tencent.inputmethod.chatterfly.plist",
        "~/Library/Saved Application State/com.tencent.inputmethod.chatterfly.savedState",
      ]

  caveats do
    logout
  end
end
