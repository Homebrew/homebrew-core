class RubyBuild < Formula
  desc "Install various Ruby versions and implementations"
  homepage "https://rbenv.org/man/ruby-build.1"
  url "https://github.com/rbenv/ruby-build/archive/refs/tags/v20261130.tar.gz"
  sha256 "e8963513c74124dd0c367919a06f940556773d06800957306231b0358a4345dc"
  license "MIT"
  compatibility_version 1
  head "https://github.com/rbenv/ruby-build.git", branch: "master"

  bottle do
    manifest_sha256 "da9f8f8650a51c1e0e6565df1cf72caa3dd3bb19c9c70841eb1f7e16574d651a"
    sha256 cellar: :any_skip_relocation, all: "5cad815a05da0a5967de930238fcab9223dd5a5b790471a3299b7e21e5413857"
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
