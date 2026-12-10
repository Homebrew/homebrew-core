class NodeBuild < Formula
  desc "Install NodeJS versions"
  homepage "https://github.com/nodenv/node-build"
  url "https://github.com/nodenv/node-build/archive/refs/tags/v5.4.65.tar.gz"
  sha256 "90dbfee86f981591f678302c0f309154c39dc7d28a12cbb54e563e141237519b"
  license "MIT"
  compatibility_version 1
  head "https://github.com/nodenv/node-build.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "0dadf73a23fa06e0c7bacfcf151e469d79ce5f7aad7d38d53511da1f29f179be"
    sha256 cellar: :any_skip_relocation, all: "b61ca695d028ddca0a6870eb0112edd25f6ddfa87bbb0726efa86a878cf85213"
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
