class Rtorrent < Formula
  desc "Ncurses BitTorrent client based on libtorrent-rakshasa"
  homepage "https://github.com/rakshasa/rtorrent"
  url "https://github.com/rakshasa/rtorrent/releases/download/v0.16.31/rtorrent-0.16.31.tar.gz"
  sha256 "77b0f5dbc7a3b34ad1cd8054607f41930604c814696b7ae2dc50486772c565fa"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "e276805e16f2039ff9778f40fd9fac93caf5c923f22177b4f81d2e0c7fd00f9f"
    sha256 cellar: :any, arm64_golden_gate: "50b882c1068c8ff899a40829647db79cf83a8e87dca53f9bcff432f936583ec4"
    sha256 cellar: :any, arm64_tahoe:       "7334a62bc2b86e59985fbfe777734791e89ba2b819c7fd5e79165dadd3e778b4"
    sha256 cellar: :any, arm64_sequoia:     "ed233926c12faf7c0991ed4bd62e6d314b53c4c70c076940c1e67d7104b824ed"
    sha256 cellar: :any, arm64_linux:       "908f66db1b29708efcec0f0a5c9d6f18fc3225165906664aa2c80dbd90abd45d"
    sha256 cellar: :any, x86_64_linux:      "d16bfdba3b83a6fc47f9d1aafbd228a5dbd70088b7d5faeda4e9d373af0927f2"
  end

  depends_on "autoconf" => :build
  depends_on "autoconf-archive" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  depends_on "libtorrent-rakshasa"
  depends_on "xmlrpc-c"

  uses_from_macos "curl"
  uses_from_macos "ncurses"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--with-xmlrpc-c", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    pid = spawn bin/"rtorrent", "-n", "-s", testpath
    sleep 10
    assert_path_exists testpath/"rtorrent.lock"
  ensure
    Process.kill("HUP", pid)
  end
end
