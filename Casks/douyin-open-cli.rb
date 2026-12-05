cask "douyin-open-cli" do
  arch arm: "arm64", intel: "amd64"
  os macos: "darwin", linux: "linux"

  version "1.0.12"
  sha256 arm:          "fdf9dba0a5b3831c256dc6ac3dc3bf87d56c0c89b132ba08a1944ccd84f4138a",
         intel:        "9c9d56f3c1d2b1f4f435a076843754f432bfeef33695582338678156ea8f11a0",
         arm64_linux:  "b29a543193581d004aff43f239304b319cb955bda3e6ba58082033211883faf8",
         x86_64_linux: "a8b0ab5a509578f9fcf4fa7539afb4931a71bdec45dd77859fd4316bb6ca7cf1"

  on_macos do
    caveats <<~EOS
      ByteDance does not sign or notarize the macOS `douyin-open-cli` binary.
      macOS Gatekeeper may block it on first run; allow it in
      System Settings -> Privacy & Security.
    EOS
  end

  url "https://lf-aihub.douyinpic.com/obj/developer/douyin-open-cli/douyin-open-cli-#{version}-#{os}-#{arch}.tar.gz"
  name "Douyin Open CLI"
  desc "Command-line client for the Douyin Open Platform"
  homepage "https://open.douyin.com/"

  livecheck do
    url "https://open.douyin.com/api/douyin/v1/cli/version/"
    strategy :json do |json|
      json.dig("data", "latest_version")
    end
  end

  binary "douyin-open-cli"

  zap trash: [
    "~/.cache/byted_auth_client",
    "~/.cache/douyin-open-cli",
    "~/.cache/pc-device-sdk-go",
    "~/.config/douyin-open-cli",
    "~/Library/Application Support/device-register",
    "~/Library/Application Support/douyin-open-cli",
    "~/Library/Caches/byted_auth_client",
    "~/Library/Caches/douyin-open-cli",
    "~/Library/Caches/pc-device-sdk-go",
  ]
end
