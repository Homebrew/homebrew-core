class NodeBuild < Formula
  desc "Install NodeJS versions"
  homepage "https://github.com/nodenv/node-build"
  url "https://github.com/nodenv/node-build/archive/refs/tags/v5.4.64.tar.gz"
  sha256 "be415528c0c0ed69817e683779199ded9f195dfeadf41d5691028fe17c4928d8"
  license "MIT"
  compatibility_version 1
  head "https://github.com/nodenv/node-build.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e62e2fdb85fc349a9e9147c584d9972af2185434965f54e76f1738329ec6a664"
    sha256 cellar: :any_skip_relocation, all: "c14eec080f5b3565c3f9094d65abe7d6217b55018bc48e492d7b8c4b11ec34f6"
  end

  depends_on "autoconf"
  depends_on "openssl@4"
  depends_on "pkgconf"

  def install
    ENV["PREFIX"] = prefix
    system "./install.sh"
  end

  test do
    system bin/"node-build", "--definitions"
  end
end
