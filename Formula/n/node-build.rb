class NodeBuild < Formula
  desc "Install NodeJS versions"
  homepage "https://github.com/nodenv/node-build"
  url "https://github.com/nodenv/node-build/archive/refs/tags/v5.8.0.tar.gz"
  sha256 "211f1dc7462554594233871a2b3c0fd6df9657d59af6615d597cf525bb6723e6"
  license "MIT"
  compatibility_version 1
  head "https://github.com/nodenv/node-build.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e4b1b8187b9a4905a9ccedd711466305e584446f9dc647ca53567e415814174e"
    sha256 cellar: :any_skip_relocation, all: "9fdd1f4c05623a18cd4e739bd3a56859cf78b40fc4ddf7dce880b1e867c9d1fb"
  end

  depends_on "autoconf"
  depends_on "openssl@4"
  depends_on "pkgconf"

  deny_network_access!

  def install
    ENV["PREFIX"] = prefix
    system "./install.sh"
  end

  test do
    system bin/"node-build", "--definitions"
  end
end
