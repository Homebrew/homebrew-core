class Sngrep < Formula
  desc "Command-line tool for displaying SIP calls message flows"
  homepage "https://github.com/irontec/sngrep"
  url "https://github.com/irontec/sngrep/releases/download/v1.10.1/sngrep-1.10.1.tar.gz"
  sha256 "ea7c0d19a9a9bc43f475483680142cd63696cc387130a3edbe47e725c112487f"
  license "GPL-3.0-or-later" => { with: "cryptsetup-OpenSSL-exception" }
  revision 1

  bottle do
    manifest_sha256 "704bd4797a227efbe8934943893e90039c1d15989ebb769bfb3fde3053d5aa2b"
    sha256 cellar: :any, arm64_golden_gate: "b795c174d160db7f1fd80d7af8832d81bcc3788824aca05a40a85473caf4e59e"
    sha256 cellar: :any, arm64_tahoe:       "f082a0c167a322716bad85d67f5f7f51792bef22ea2aeb016e2177c490d050c8"
    sha256 cellar: :any, arm64_sequoia:     "587011888965525f3f15b1b19efba1e5d6325f7ab63bcfdea3229e6f6f05a43f"
    sha256 cellar: :any, arm64_linux:       "030fd0c622acd6a94fd7201b4a1da898b974cb914023799f39f74e9d959c90e5"
    sha256 cellar: :any, x86_64_linux:      "24c33b7620c4a3ff0b62838e04549528a04a93cf87c4304d271693dd361ee1be"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "pkgconf" => :build

  depends_on "ncurses"
  depends_on "openssl@4"

  uses_from_macos "libpcap"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    ENV.append_to_cflags "-I#{formula_opt_include("ncurses")}/ncursesw" if OS.linux?

    system "./bootstrap.sh"
    system "./configure", "--disable-silent-rules",
                          "--with-openssl",
                          "--with-zlib",
                          *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"sngrep", "-NI", test_fixtures("test.pcap")

    cp test_fixtures("test.pcap"), testpath
    system "gzip", "test.pcap"
    system bin/"sngrep", "-NI", "test.pcap.gz"
  end
end
