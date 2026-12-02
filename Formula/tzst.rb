class Tzst < Formula
  include Language::Python::Virtualenv

  desc "Zstandard-compressed tar archive utility"
  homepage "https://github.com/xixu-me/tzst"
  url "https://files.pythonhosted.org/packages/9a/e8/a5485d63b9df7ba10a9e4af449d45fc6506abb4a983ffa017244b5b7a803/tzst-1.3.5.tar.gz"
  sha256 "41ff7df17b120309ac5c79a5d7e1ee1e4b663b7ecaf5196609bca900751978b0"
  license "BSD-3-Clause"

  depends_on "cffi"
  depends_on "python@3.14"

  resource "zstandard" do
    url "https://files.pythonhosted.org/packages/fd/aa/3e0508d5a5dd96529cdc5a97011299056e14c6505b678fd58938792794b1/zstandard-0.25.0.tar.gz"
    sha256 "7713e1179d162cf5c7906da876ec2ccb9c3a9dcbdffef0cc7f70c3667a205f0b"
  end

  def install
    virtualenv_install_with_resources
  end

  test do
    (testpath/"input.txt").write "Homebrew"
    system bin/"tzst", "a", "archive.tzst", "input.txt"
    system bin/"tzst", "t", "archive.tzst"
    system bin/"tzst", "x", "archive.tzst", "--output", "extracted"
    assert_equal "Homebrew", (testpath/"extracted/input.txt").read
  end
end
