class Rtorrent < Formula
  desc "Ncurses BitTorrent client based on libtorrent-rakshasa"
  homepage "https://github.com/rakshasa/rtorrent"
  url "https://github.com/rakshasa/rtorrent/releases/download/v0.16.30/rtorrent-0.16.30.tar.gz"
  sha256 "26223bba538b55247bc8110c0e3a14db19534b5209024586bcae033dadeeb6fc"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "43f31b659cd0ec77e852f11f4694e2e5aeb2636157435a2c6d72bab49f6430e9"
    sha256 cellar: :any, arm64_golden_gate: "6eddea352a032d6d73ca286285aeff9d95c7762156bfd329cd7d1b82a00f9d60"
    sha256 cellar: :any, arm64_tahoe:       "32cb4de4d255733c374d9d332f326e10988f4b104b503dbd3deeb39b391769db"
    sha256 cellar: :any, arm64_sequoia:     "66ea5c1e17cde599b98c777fdf3d76b6a1740a5d5ffbbc6f4ff6e258af141cf6"
    sha256 cellar: :any, arm64_linux:       "0a85ecd81285c1e4df996fd4320f94dff7542ac6fdfd6a24943b555402dc5815"
    sha256 cellar: :any, x86_64_linux:      "285ea50e3727942ac9d755f0a5d348175a4076c2b18f32cc564eab5d2de9c331"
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
