class NodeBuild < Formula
  desc "Install NodeJS versions"
  homepage "https://github.com/nodenv/node-build"
  url "https://github.com/nodenv/node-build/archive/refs/tags/v5.5.0.tar.gz"
  sha256 "6be184b54d4f1078c26450065bf3846f800c3d5918c66336bc6561d5a70fe2b0"
  license "MIT"
  compatibility_version 1
  head "https://github.com/nodenv/node-build.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e4b62d9c2b951a8a7a30cf21b1e69003dc67109199e6d60d80c22ade224c3c23"
    sha256 cellar: :any_skip_relocation, all: "8fddc17b68176eccedc45621b5795db3cd557fbf52b6daefc294b4b27f1a2e6d"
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
