class Setconf < Formula
  include Language::Python::Shebang

  desc "Utility for easily changing settings in configuration files"
  homepage "https://setconf.roboticoverlords.org/"
  url "https://setconf.roboticoverlords.org/setconf-0.7.8.tar.xz"
  sha256 "858bdf8fc1d351c2e5c95bc629a6fbc9ef5f89ac906f3f31e7117299e57917be"
  license "GPL-2.0-or-later"
  head "https://github.com/xyproto/setconf.git", branch: "main"

  bottle do
    manifest_sha256 "0bcaf604921fc50ab38ff0a8a76c997ce232bffd26413119be242cb3b3f41291"
    sha256 cellar: :any_skip_relocation, all: "7179e53a32074d0230f3d5c721054d6e1782d1f92093dfaf624e2b31fbfbe569"
  end

  uses_from_macos "python"

  deny_network_access!

  def install
    rewrite_shebang detected_python_shebang(use_python_from_path: true), "setconf.py"
    bin.install "setconf.py" => "setconf"
    man1.install "setconf.1.gz"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/setconf --version")
    system bin/"setconf", "--test"
  end
end
