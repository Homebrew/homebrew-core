class NodeBuild < Formula
  desc "Install NodeJS versions"
  homepage "https://github.com/nodenv/node-build"
  url "https://github.com/nodenv/node-build/archive/refs/tags/v5.8.3.tar.gz"
  sha256 "d74631611e1b4d600d8bcd962c2a0801de17cafcdf98bea0d517abcdb8f003cb"
  license "MIT"
  compatibility_version 1
  head "https://github.com/nodenv/node-build.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "8a06804e8946e856a4a166171ff819d886b703dead557b3e0e0469658c634689"
    sha256 cellar: :any_skip_relocation, all: "3fc695120ad33ce992cf4c97c2ffa522f82c6d5ba328d9488eeaf0a091781f0f"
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
