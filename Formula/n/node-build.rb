class NodeBuild < Formula
  desc "Install NodeJS versions"
  homepage "https://github.com/nodenv/node-build"
  url "https://github.com/nodenv/node-build/archive/refs/tags/v5.6.0.tar.gz"
  sha256 "4a1050bedd5a8e5039be012b8c1c2f0e53f882d9f0859b63425e3c45d51e8714"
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
