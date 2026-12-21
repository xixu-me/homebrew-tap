class ConcordProxy < Formula
  desc "Rule-based proxy core written in Rust, compatible with Clash profiles"
  homepage "https://github.com/concord-net/concord"
  url "https://github.com/concord-net/concord/archive/refs/tags/v0.1.1+3.tar.gz"
  version "0.1.1+3"
  sha256 "9d957ac76f898ff7598524f46b77ef1a123cc62bc8f32534592405622836ec6b"
  license "GPL-3.0-or-later"
  head "https://github.com/concord-net/concord.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+(?:\+\d+)?)$/i)
    strategy :github_latest
  end

  depends_on "cmake" => :build
  depends_on "go" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "llvm" => :build
  end

  conflicts_with "concord", because: "both install a concord binary"

  def install
    go_version = Utils.safe_popen_read("go", "env", "GOVERSION").strip
    inreplace "crates/tsnet/go/go.mod", /^toolchain go\S+$/, "toolchain #{go_version}"

    arch = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"
    target = "#{arch}-#{os}"

    # crates/tsnet/build.rs clears the environment before invoking cgo, so it
    # cannot run Homebrew's superenv compiler shims (which require HOMEBREW_*).
    # On macOS, also set the final install_name before codesign and SHA-256
    # pinning so Homebrew's fix_dynamic_linkage does not modify the dylib and
    # invalidate the embedded CONCORD_TSNET_SHA256 pin.
    if OS.mac?
      inreplace "crates/tsnet/build_plan.rs", '("clang".into(), rest)', '("/usr/bin/clang".into(), rest)'
      inreplace "crates/tsnet/build.rs",
                '"-s -w -buildid="',
                %Q("-s -w -buildid= -extldflags=-Wl,-install_name,#{opt_libexec}/libconcord_tsnet.dylib")
    else
      non_shim_path = ENV["PATH"].split(File::PATH_SEPARATOR)
                                 .reject { |p| p.include?("/shims/") }
                                 .join(File::PATH_SEPARATOR)
      ENV["CC_#{target.tr("-", "_")}"] = which(ENV.cc, non_shim_path)
    end

    ENV["GOTOOLCHAIN"] = "local"
    system "cargo", "run", "--locked", "-p", "xtask", "--",
           "dist", "--target", target, "--out", buildpath/"dist"

    libexec.install buildpath/"dist/concord"
    libexec.install buildpath/"dist"/shared_library("libconcord_tsnet")
    bin.write_exec_script libexec/"concord"

    (buildpath/"config.yaml").write <<~YAML
      # Document: https://github.com/concord-net/concord/blob/main/docs/usage.md
      mixed-port: 7890
    YAML
    pkgetc.install "config.yaml"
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
    assert_match "Usage: concord run", shell_output("#{bin}/concord run --help")

    (testpath/"config.yaml").write <<~YAML
      mixed-port: #{free_port}
    YAML
    output = shell_output("#{bin}/concord -t -c #{testpath}/config.yaml")
    assert_equal [], JSON.parse(output)["warnings"]
  end
end
