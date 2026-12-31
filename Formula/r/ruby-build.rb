class RubyBuild < Formula
  desc "Install various Ruby versions and implementations"
  homepage "https://rbenv.org/man/ruby-build.1"
  url "https://github.com/rbenv/ruby-build/archive/refs/tags/v20261231.tar.gz"
  sha256 "3531c6015048726dcff47dc55ba0e20ff049ddfaed507790095d3187646d8046"
  license "MIT"
  compatibility_version 1
  head "https://github.com/rbenv/ruby-build.git", branch: "master"

  bottle do
    manifest_sha256 "ff6da98390600663fc80a91ebf72286d7626532e045186d2e492dfe95b9f36ca"
    sha256 cellar: :any_skip_relocation, all: "8505a624fb9f5d830b5cab0c5dfaf3ff866397e9fbd4836e6d782698810d8cb6"
  end

  depends_on "autoconf"
  depends_on "libyaml"
  depends_on "openssl@4"
  depends_on "pkgconf"
  depends_on "readline"

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ruby-build --version")

    assert_match "2.0.0", shell_output("#{bin}/ruby-build --definitions")
  end
end
