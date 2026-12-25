class RubyBuild < Formula
  desc "Install various Ruby versions and implementations"
  homepage "https://rbenv.org/man/ruby-build.1"
  url "https://github.com/rbenv/ruby-build/archive/refs/tags/v20261226.tar.gz"
  sha256 "cdcbfee7c1f5fed1819450826128b070026f4b4fd9817973369354ec6fef05ce"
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
