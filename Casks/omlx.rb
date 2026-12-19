cask "omlx" do
  version "0.8.7"

  on_sequoia do
    sha256 "ea8a5a989fe841f5c47d120a8bcadce81491608c598dfd7fcad0a96922bb1320"

    url "https://github.com/jundot/omlx/releases/download/v#{version}/oMLX-#{version}-macos15-sequoia.dmg"
  end
  on_tahoe :or_newer do
    sha256 "61cf3c0fceaf49dd9e0c212b01eec222296379a932f7f8014a0f96d7fa3d6131"

    url "https://github.com/jundot/omlx/releases/download/v#{version}/oMLX-#{version}-macos26-27.dmg"
  end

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
