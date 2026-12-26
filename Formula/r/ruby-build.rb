class RubyBuild < Formula
  desc "Install various Ruby versions and implementations"
  homepage "https://rbenv.org/man/ruby-build.1"
  url "https://github.com/rbenv/ruby-build/archive/refs/tags/v20261226.tar.gz"
  sha256 "cdcbfee7c1f5fed1819450826128b070026f4b4fd9817973369354ec6fef05ce"
  license "MIT"
  compatibility_version 1
  head "https://github.com/rbenv/ruby-build.git", branch: "master"

  bottle do
    manifest_sha256 "dd7bf9da591b3dd7f6b9a33c37572f4e05db730f57c7cff79fb917c45950ae3c"
    sha256 cellar: :any_skip_relocation, all: "857a1d83c8464f6792be794d1add3f7590b38ccb6af4198489b1bcf5e2446731"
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
