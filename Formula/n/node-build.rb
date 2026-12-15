class NodeBuild < Formula
  desc "Install NodeJS versions"
  homepage "https://github.com/nodenv/node-build"
  url "https://github.com/nodenv/node-build/archive/refs/tags/v6.0.2.tar.gz"
  sha256 "9dd130de5bdae4c1671e42184de41d83a76d4fb15c154e795c1d3812391c71c5"
  license "MIT"
  compatibility_version 1
  head "https://github.com/nodenv/node-build.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5a2a4e64605d099bab1fc055abab641f8e0753391067cb769a2779d14f8dff87"
    sha256 cellar: :any_skip_relocation, all: "e85d2d622ade2afe5152b4752c40a97e908b65ca04d51a5ebd70d56106e38286"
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
