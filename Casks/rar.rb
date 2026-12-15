cask "rar" do
  version "7.30"
  sha256 "c13cb0b0c28c20c2665183641cb98e603208f4ed0bce25eadaffa757ef4c2a49"

  url "https://www.rarlab.com/rar/rarmacos-arm64-#{version.no_dots}.tar.gz"
  name "RAR Archiver"
  desc "Archive manager for data compression and backups"
  homepage "https://www.rarlab.com/"

  livecheck do
    url "https://www.rarlab.com/download.htm"
    regex(/>\s*RAR\s+for\s+macOS(?:\s+ARM64)?\s+v?(\d+(?:\.\d+)+)\s*</i)
  end

  depends_on arch: :arm64
  depends_on :macos

  binary "rar/rar"
  binary "rar/unrar"
  artifact "rar/default.sfx", target: "#{HOMEBREW_PREFIX}/lib/default.sfx"
  artifact "rar/rarfiles.lst", target: "#{HOMEBREW_PREFIX}/etc/rarfiles.lst"

  zap :not_required

  caveats <<~EOS
    RARLAB does not sign or notarize the macOS `rar` and `unrar` binaries.
    macOS Gatekeeper may block them on first run; allow them in
    System Settings -> Privacy & Security.
  EOS
end
