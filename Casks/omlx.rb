cask "omlx" do
  version "0.8.9"

  on_sequoia do
    sha256 "9ba54443d82b6180d3396eb689c098b026a9b15b1eb599d884a0698dd8b8f412"

    url "https://github.com/jundot/omlx/releases/download/v#{version}/oMLX-#{version}-macos15-sequoia.dmg"
  end
  on_tahoe :or_newer do
    sha256 "a8d48a76ebf0253cea0bbca61ebe8d3c39af0c19877b63ffca7676080a6264f9"

    url "https://github.com/jundot/omlx/releases/download/v#{version}/oMLX-#{version}-macos26-27.dmg"
  end

  name "oMLX"
  desc "LLM inference server with continuous batching and SSD caching"
  homepage "https://github.com/jundot/omlx"

  livecheck do
    skip "The tap checks upstream releases for all macOS variants in its autobump workflow."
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
