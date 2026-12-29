class Rtorrent < Formula
  desc "Ncurses BitTorrent client based on libtorrent-rakshasa"
  homepage "https://github.com/rakshasa/rtorrent"
  url "https://github.com/rakshasa/rtorrent/releases/download/v0.16.33/rtorrent-0.16.33.tar.gz"
  sha256 "2ca0b3472d9de1d1f562787f2242a8803c3e767c37fc675919bbdfa0acd82b24"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "31a2d676981e8790a17d535b4c55b37036fb55baaa49ab0df2399d3c1ea48864"
    sha256 cellar: :any, arm64_golden_gate: "a18144d3af26e45f745ee83c5a11d45e90908230a7c4f73f09b97631ded86c41"
    sha256 cellar: :any, arm64_tahoe:       "eb3f2ee697cd57b22d6cfa971ba99e36555aebf8c2792657c39a1b474ae5c137"
    sha256 cellar: :any, arm64_sequoia:     "a26aff6cf5c22d15b7e55f7a1b5c00bd9981323c348ccdceda9ccab6749b6b3d"
    sha256 cellar: :any, arm64_linux:       "cbfa9ba031961b65fa393511d5e9b532d3056ddf4cbc05580d81382a0ff414a7"
    sha256 cellar: :any, x86_64_linux:      "f36eb6ef2b2b2481263b2c880942e20b26f72b4d2c37e113289d9d5b9e0dc612"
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
