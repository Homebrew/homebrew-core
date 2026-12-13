class NodeBuild < Formula
  desc "Install NodeJS versions"
  homepage "https://github.com/nodenv/node-build"
  url "https://github.com/nodenv/node-build/archive/refs/tags/v6.0.1.tar.gz"
  sha256 "124cad62178f79f2cba3dc84df57d3dae6836d715e1c68212c0cf6d9c57f0a6c"
  license "MIT"
  compatibility_version 1
  head "https://github.com/nodenv/node-build.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "d3bbff93546654ed5dc377a363cebd528c35d7a782eaa4c2f7fc659ecf372b07"
    sha256 cellar: :any_skip_relocation, all: "b0ba53a8dd581b9e071991349c4f7a87b95177cda1fb6adfe3b390041136e570"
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
