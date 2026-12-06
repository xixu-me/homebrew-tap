cask "omlx" do
  os_suffix = "macos26-27"
  dmg_sha256 = "fde2a188deaf4d80ba17a3c1d40723a05db0f90b07a33ddaa030c58d1bd49e39"
  if OnSystem.os_condition_met?(:sequoia, :or_older)
    os_suffix = "macos15-sequoia"
    dmg_sha256 = "ff087eba871e4394dab2427b296c080e93c139c83cb438e8c7d861193b339e5b"
  end

  version "0.8.5"
  sha256 dmg_sha256

  url "https://github.com/jundot/omlx/releases/download/v#{version}/oMLX-#{version}-#{os_suffix}.dmg"
  name "oMLX"
  desc "LLM inference server with continuous batching and SSD caching"
  homepage "https://omlx.ai/"

  # The "latest" release on GitHub can sometimes be a dev or RC version, so we
  # have to check all releases to identify the latest stable version.
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :sequoia

  app "oMLX.app"
  binary "#{appdir}/oMLX.app/Contents/MacOS/omlx-cli", target: "omlx"
  binary "#{appdir}/oMLX.app/Contents/MacOS/omlx-cluster-python"

  uninstall quit:   "app.omlx",
            signal: ["TERM", "app.omlx"]

  zap trash: [
    "~/.omlx",
    "~/Library/Application Support/CrashReporter/oMLX_*.plist",
    "~/Library/Application Support/oMLX",
    "~/Library/Caches/app.omlx",
    "~/Library/HTTPStorages/app.omlx",
    "~/Library/HTTPStorages/app.omlx.binarycookies",
    "~/Library/Preferences/app.omlx.plist",
    "~/Library/Saved Application State/app.omlx.savedState",
  ]
end
