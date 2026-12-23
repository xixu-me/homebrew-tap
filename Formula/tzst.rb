class Tzst < Formula
  include Language::Python::Virtualenv

  desc "Zstandard-compressed tar archive utility"
  homepage "https://github.com/xixu-me/tzst"
  url "https://files.pythonhosted.org/packages/9a/e8/a5485d63b9df7ba10a9e4af449d45fc6506abb4a983ffa017244b5b7a803/tzst-1.3.5.tar.gz"
  sha256 "41ff7df17b120309ac5c79a5d7e1ee1e4b663b7ecaf5196609bca900751978b0"
  license "BSD-3-Clause"
  head "https://github.com/xixu-me/tzst.git", branch: "main"

  depends_on "python@3.15"
  depends_on "zstd"

  resource "zstandard" do
    url "https://files.pythonhosted.org/packages/a9/ba/74dc874b4da1f85dd007ab39aa8e3d740638c7f23b771241b91dc55fbff9/zstandard-0.26.0.tar.gz"
    sha256 "f8512a3ab00919f3a0352a02478b342bf33f6e71909a07e68a30a87b16c96471"
  end

  def install
    venv = virtualenv_install_with_resources(without: "zstandard")

    resource("zstandard").stage do
      system "python3.15", "-m", "pip", "--python=#{venv.root}/bin/python",
             "install",
             "--config-settings=--build-option=--system-zstd",
             "--config-settings=--build-option=--no-cffi-backend",
             *std_pip_args(prefix: false, build_isolation: true),
             "."
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tzst --version")

    (testpath/"input.txt").write "Homebrew"
    system bin/"tzst", "a", "archive.tzst", "input.txt"
    assert_match "input.txt", shell_output("#{bin}/tzst l archive.tzst")
    system bin/"tzst", "t", "archive.tzst"
    system bin/"tzst", "x", "archive.tzst", "--output", "extracted"
    assert_equal "Homebrew", (testpath/"extracted/input.txt").read
  end
end
