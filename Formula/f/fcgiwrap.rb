class Fcgiwrap < Formula
  desc "CGI support for Nginx"
  homepage "https://www.nginx.com/resources/wiki/start/topics/examples/fcgiwrap/"
  url "https://github.com/gnosek/fcgiwrap/archive/refs/tags/1.1.1.tar.gz"
  sha256 "b71f0dff6513f60ffaa8dd17f0f4f09beb815861df0a724eb03faf339c6bb387"
  license "MIT"

  bottle do
    manifest_sha256 "f23e71047dd6261b6415cdaa7789202ad8cebfbc420310d3c740449be23b6415"
    sha256 cellar: :any, arm64_golden_gate: "ad450fee8f2cda1d053086fb58442aaf4cd11e84d2124acbf862e73c7464e5ec"
    sha256 cellar: :any, arm64_tahoe:       "6798c9702b7d1adc859d013c24cb53c180054974f8d6114eb5fd163eee633f2c"
    sha256 cellar: :any, arm64_sequoia:     "d6b298271744f6655bc029fd568f4cf102db121ea62290382688455324b8ccee"
    sha256 cellar: :any, arm64_linux:       "434a2d43db7babfd8f0eaa52db24115b25f4d39808464a94df1e2f492d6398b9"
    sha256 cellar: :any, x86_64_linux:      "33012946fcf5cbeef181114fbc3907a0366c39da8c54a24e413b6489c6b85197"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build
  depends_on "fcgi"

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--mandir=#{man}", *std_configure_args
    system "make", "install"
  end

  test do
    assert_match "Invokes CGI scripts as FCGI.", shell_output("#{sbin}/fcgiwrap -h")
  end
end
