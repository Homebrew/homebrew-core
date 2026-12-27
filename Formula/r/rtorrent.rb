class Rtorrent < Formula
  desc "Ncurses BitTorrent client based on libtorrent-rakshasa"
  homepage "https://github.com/rakshasa/rtorrent"
  url "https://github.com/rakshasa/rtorrent/releases/download/v0.16.32/rtorrent-0.16.32.tar.gz"
  sha256 "9e974d3580efa29294d8351bb8bd7c6aada84820e056affdd907114c2924bc55"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "92f3f9f80b2169656d6b9186e587a2989624d92977f1e6f2cdde2739c7e6dcec"
    sha256 cellar: :any, arm64_golden_gate: "9f586ac9b2c63ad1f8071f08a2c5096173e6872539451111352a25a1a8e28825"
    sha256 cellar: :any, arm64_tahoe:       "1dfb22a48bd7bb8c1ceb6897f862a4304f9b1d980952845b8eb03ce8b9c27215"
    sha256 cellar: :any, arm64_sequoia:     "e9142c062d800351c6bc7d795442b34af13881adbaf98e46463ecaaa2c9fa4b7"
    sha256 cellar: :any, arm64_linux:       "6f8e7b9003996ca0de474c6bf36f9e37100414d3e6dd9d2a47532ebf4c8ef6e9"
    sha256 cellar: :any, x86_64_linux:      "3dd5cd9d12d186dfb571cbeb4caf3786a837c6742034eea6ceba73f89438301d"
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
