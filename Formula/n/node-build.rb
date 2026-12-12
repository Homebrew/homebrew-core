class NodeBuild < Formula
  desc "Install NodeJS versions"
  homepage "https://github.com/nodenv/node-build"
  url "https://github.com/nodenv/node-build/archive/refs/tags/v5.7.0.tar.gz"
  sha256 "68047399448286a3b387c136910d82ab9bb2b025fe94f7e4d9ac36684214e42c"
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
