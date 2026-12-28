class NodeBuild < Formula
  desc "Install NodeJS versions"
  homepage "https://github.com/nodenv/node-build"
  url "https://github.com/nodenv/node-build/archive/refs/tags/v6.0.3.tar.gz"
  sha256 "90726ab94cb96388764d5c72fecb7cb42069656c4237b5886eef4faa6b4cc2b3"
  license "MIT"
  compatibility_version 1
  head "https://github.com/nodenv/node-build.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6cb09ef007a5486fa97b9510b0309855d53fed1ee30aa62da770e13f84cf8ac3"
    sha256 cellar: :any_skip_relocation, all: "688b8d7e98635fd1f9d2875d526e392f117c457e7d31dacdfa1213e51646e9a1"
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
