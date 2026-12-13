class N < Formula
  desc "Node version management"
  homepage "https://github.com/tj/n"
  url "https://github.com/tj/n/archive/refs/tags/v12.0.0.tar.gz"
  sha256 "3fbcf08440f25df6b1fd415c5f7fb860ef6c76a3c3d8e72c5bfa73b24f45bf84"
  license "MIT"
  head "https://github.com/tj/n.git", branch: "master"

  bottle do
    manifest_sha256 "33e81185ba8ef5ed24df13f6a43c1c9f7f141e25b97b41f84ec44125165c7c74"
    sha256 cellar: :any_skip_relocation, all: "7d9c380a97d3f1fca3a468cb945038a721a1891f20b276b965d03d0f05de51b1"
  end

  deny_network_access!

  def install
    bin.mkdir
    system "make", "PREFIX=#{prefix}", "install"
  end

  test do
    system bin/"n", "ls"
  end
end
