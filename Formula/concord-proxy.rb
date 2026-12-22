class ConcordProxy < Formula
  desc "Rule-based proxy core written in Rust, compatible with Clash profiles"
  homepage "https://github.com/concord-net/concord"
  version "0.1.1+3"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:\+\d+)?)$/i)
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/concord-net/concord/releases/download/v0.1.1%2B3/concord-v0.1.1.3-aarch64-apple-darwin.tar.gz"
      sha256 "a4c83393613c041dc7f157412319b4b63158e3cb8af8f3c922b78b63aed6dda7"
    end
    on_intel do
      url "https://github.com/concord-net/concord/releases/download/v0.1.1%2B3/concord-v0.1.1.3-x86_64-apple-darwin.tar.gz"
      sha256 "20820e713e6bf90a99aee0a209d8f54f655b10b817466548f9b867061337356a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/concord-net/concord/releases/download/v0.1.1%2B3/concord-v0.1.1.3-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "7af21d566a705929b4e764288dcf3e52af14a5df19b38899d77230e7579c5fec"
    end
    on_intel do
      url "https://github.com/concord-net/concord/releases/download/v0.1.1%2B3/concord-v0.1.1.3-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "2715bc68651ac544b02f5d8c10c9fc4aeac22cd1a024a0367e26f8e483614811"
    end
  end

  conflicts_with "concord", because: "both install a concord binary"

  def install
    libexec.install "concord"

    # On macOS, Homebrew's fix_dynamic_linkage rewrites LC_ID_DYLIB and re-signs
    # Mach-O dylibs in the keg, which would invalidate concord's embedded
    # CONCORD_TSNET_SHA256 pin. Stage it gzipped and unpack in post_install_steps.
    if OS.mac?
      system "gzip", "-n", "libconcord_tsnet.dylib"
      libexec.install "libconcord_tsnet.dylib.gz"
    else
      libexec.install "libconcord_tsnet.so"
    end

    bin.write_exec_script libexec/"concord"

    (buildpath/"config.yaml").write <<~YAML
      # Document: https://github.com/concord-net/concord/blob/main/docs/usage.md
      mixed-port: 7890
    YAML
    pkgetc.install "config.yaml"
  end

  post_install_steps do
    on_macos do
      install_gzipped_executable "libconcord_tsnet.dylib.gz", "libconcord_tsnet.dylib",
                                 source_base: :libexec, target_base: :libexec
    end
  end

  def caveats
    <<~EOS
      You need to customize #{etc}/concord-proxy/config.yaml.
    EOS
  end

  service do
    run [opt_bin/"concord", "run", "-d", etc/"concord-proxy"]
    keep_alive true
    working_dir etc/"concord-proxy"
    log_path var/"log/concord-proxy.log"
    error_log_path var/"log/concord-proxy.log"
  end

  test do
    assert_path_exists libexec/shared_library("libconcord_tsnet")
    assert_match "Usage: concord run", shell_output("#{bin}/concord run --help")

    (testpath/"config.yaml").write <<~YAML
      mixed-port: #{free_port}
    YAML
    output = shell_output("#{bin}/concord -t -c #{testpath}/config.yaml")
    assert_equal [], JSON.parse(output)["warnings"]
  end
end
