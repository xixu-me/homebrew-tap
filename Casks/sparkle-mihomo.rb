cask "sparkle-mihomo" do
  arch arm: "arm64", intel: "x64"

  version "1.26.12"
  sha256 arm:   "b82a3a1800d388964aa5a3fb9f75493408297e0e08fb9eb05dd42d03fc08f2a1",
         intel: "eea2733e60696d5f2bc01c1e53bd0caa2b261bf6fcfd026a1d6e328fe06b6a8c"

  url "https://github.com/xishang0128/sparkle/releases/download/#{version}/sparkle-macos-#{version}-#{arch}.pkg"
  name "Sparkle"
  desc "Mihomo proxy client"
  homepage "https://github.com/xishang0128/sparkle"

  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  auto_updates true
  depends_on macos: :ventura

  pkg "sparkle-macos-#{version}-#{arch}.pkg"

  uninstall launchctl:  [
              "sparkle.helper",
              "SparkleService",
            ],
            quit:       "sparkle.app",
            login_item: { path: "/Applications/Sparkle.app" },
            pkgutil:    "sparkle.app",
            delete:     [
              "/Applications/Sparkle.app",
              "/Library/LaunchDaemons/sparkle.helper.plist",
              "/Library/LaunchDaemons/SparkleService.plist",
              "/Library/PrivilegedHelperTools/sparkle.helper",
            ]

  zap delete: [
        "/tmp/sparkle-helper.sock",
        "/tmp/sparkle-mihomo-api-noperm.sock",
        "/tmp/sparkle-mihomo-api.sock",
        "/tmp/sparkle-mihomo-external.sock",
        "/tmp/sparkle-service.log",
        "/tmp/sparkle-service.previous.log",
        "/tmp/sparkle-service.sock",
        "/tmp/sparkle.helper",
        "/var/log/SparkleService.*.log",
        "/var/root/Library/Application Support/sparkle",
      ],
      trash:  [
        "~/Library/Application Support/com.apple.sharedfilelist/com.apple.LSSharedFileList.ApplicationRecentDocuments/sparkle.app.sfl*",
        "~/Library/Application Support/{Sparkle,sparkle}",
        "~/Library/Caches/sparkle.app",
        "~/Library/Caches/sparkle.app.ShipIt",
        "~/Library/HTTPStorages/sparkle.app",
        "~/Library/Logs/Sparkle",
        "~/Library/Preferences/sparkle.app.plist",
        "~/Library/Saved Application State/sparkle.app.savedState",
      ]
end
