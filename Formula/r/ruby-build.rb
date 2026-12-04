class RubyBuild < Formula
  desc "Install various Ruby versions and implementations"
  homepage "https://rbenv.org/man/ruby-build.1"
  url "https://github.com/rbenv/ruby-build/archive/refs/tags/v20261204.1.tar.gz"
  sha256 "12eb0249579f5b8d999fac10042f7fc9a392fbee819a7d668d205bf36d2b7867"
  license "MIT"
  compatibility_version 1
  head "https://github.com/rbenv/ruby-build.git", branch: "master"

  bottle do
    manifest_sha256 "53dc0f825f4d75abf41f030b2d576fd1891cf24ea125deb9d68407b7aecd2bf2"
    sha256 cellar: :any_skip_relocation, all: "479c8bc42967c670458bb5225d00f87c1a835577afbe5a0e3496e7cf435192e7"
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
