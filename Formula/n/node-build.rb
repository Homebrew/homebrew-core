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
    manifest_sha256 "2429daad3339c551f28ad31a3f3c66e9248ccec9545c90461a7efd77051d637a"
    sha256 cellar: :any_skip_relocation, all: "f5d50514a9337fc4b2926aa0dc2b08beebc2f801cf5027dbae08131b95b4a561"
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
