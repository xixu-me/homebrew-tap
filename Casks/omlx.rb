cask "omlx" do
  version "0.8.8"

  on_sequoia do
    sha256 "4cb3db5b249fb812f899fea5bbcb99cee7193a025a2e6262a8b1b7226d9f31a5"

    url "https://github.com/jundot/omlx/releases/download/v#{version}/oMLX-#{version}-macos15-sequoia.dmg"
  end
  on_tahoe :or_newer do
    sha256 "cfe85a3fd7f022ed467a80c406fa28447befdd90d72889a1d761f0ef5e4614de"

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
