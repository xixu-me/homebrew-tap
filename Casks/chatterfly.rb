cask "chatterfly" do
  version "1.0.14.13637,2026112800"
  sha256 "23a1bb21f200894a3323b5b0aadcd0e6e50d1452051a4c7b91e51334d8e7eb34"

  url "https://chatterfly.gtimg.com/fe/pkg/#{version.csv.second}/Chatterfly_V#{version.csv.first}.zip"
  name "Chatterfly"
  desc "AI voice input assistant"
  homepage "https://chatterfly.tencent.com/"

  livecheck do
    url "https://chatterfly.tencent.com/changelog"
    regex(/__DOWNLOAD_CONFIG__\s*=\s*(\{.*?\})\s*;/m)
    strategy :page_match do |page, regex|
      match = page.match(regex)
      next if match.blank?

      mac = JSON.parse(match[1])["mac"]
      download = mac&.fetch("url", nil)&.match(
        %r{\Ahttps://chatterfly\.gtimg\.com/fe/pkg/(\d+)/Chatterfly_V(\d+(?:\.\d+)+)\.zip\z}i,
      )
      next if download.blank? || download[2] != mac["version"]

      "#{download[2]},#{download[1]}"
    end
  end

  auto_updates true
  depends_on macos: :monterey
  container nested: "Chatterfly_V#{version.csv.first}.app/Contents/Resources/ChatterFly.zip"

  input_method "Chatterfly.app", target: "/Library/Input Methods/Chatterfly.app"

  postflight_steps do
    run "/usr/bin/install",
        args: [
          "-o",
          "root",
          "-g",
          "wheel",
          "-m",
          "0644",
          "{{staged_path}}/com.tencent.ChatterflyServices.plist",
          "{{staged_path}}/com.tencent.ChatterflyTaskManager.plist",
          "/Library/LaunchAgents",
        ],
        sudo: true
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

  zap trash: [
    "~/Library/Application Support/Chatterfly",
    "~/Library/Application Support/com.tencent.ChatterflyPreference",
    "~/Library/Application Support/com.tencent.ChatterflyTaskManager",
    "~/Library/Application Support/com.tencent.inputmethod.chatterfly",
    "~/Library/Caches/ChatterflyServices",
    "~/Library/Caches/com.tencent.ChatterflyPreference",
    "~/Library/Caches/com.tencent.ChatterflyTaskManager",
    "~/Library/Caches/com.tencent.inputmethod.chatterfly",
    "~/Library/Caches/com.tencent.yuanbao.installType",
    "~/Library/HTTPStorages/ChatterflyServices",
    "~/Library/HTTPStorages/com.tencent.ChatterflyPreference",
    "~/Library/HTTPStorages/com.tencent.ChatterflyTaskManager",
    "~/Library/HTTPStorages/com.tencent.inputmethod.chatterfly",
    "~/Library/Logs/Chatterfly",
    "~/Library/Preferences/ChatterflyServices.plist",
    "~/Library/Preferences/com.tencent.ChatterflyPreference.plist",
    "~/Library/Preferences/com.tencent.ChatterflyTaskManager.plist",
    "~/Library/Preferences/com.tencent.inputmethod.chatterfly.plist",
    "~/Library/Saved Application State/com.tencent.inputmethod.chatterfly.savedState",
  ]

  caveats do
    logout
  end
end
