class RubyBuild < Formula
  desc "Install various Ruby versions and implementations"
  homepage "https://rbenv.org/man/ruby-build.1"
  url "https://github.com/rbenv/ruby-build/archive/refs/tags/v20261209.tar.gz"
  sha256 "4a1d6ff9b1d8ae234c2b18c32e12b133071be1d62017c1038dbed2a448114977"
  license "MIT"
  compatibility_version 1
  head "https://github.com/rbenv/ruby-build.git", branch: "master"

  bottle do
    manifest_sha256 "b57b16699edf0460d96a1792af90cebb46766902b44b6014d5ce53a79db69572"
    sha256 cellar: :any_skip_relocation, all: "6b9b99032c9fd465801a02a6c49bea888b88a96220faa2354a512ad7b6370207"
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
