class Tin < Formula
  desc "Threaded, NNTP-, and spool-based UseNet newsreader"
  homepage "http://www.tin.org"
  # https://www.tin.org/mirrors.html
  url "ftp://ftp.tin.org/pub/news/clients/tin/v2.6/tin-2.6.7.tar.xz"
  mirror "https://sunsite.icm.edu.pl/pub/unix/news/tin/v2.6/tin-2.6.7.tar.xz"
  sha256 "bfb87eed1f44b814e798921ef99ba02b532dc38c8ee313f4b8ec7274311fbc5f"
  license "BSD-3-Clause"

  livecheck do
    url :homepage
    regex(%r{tin-current\.t.*?>TIN v?(\d+(?:\.\d+)+)</A>.*?stable}i)
  end

  bottle do
    manifest_sha256 "ef0eafba9067998626217d787d7388e5f681369267f1fec751ab0187ff7ab793"
    sha256               arm64_golden_gate: "4ecc07fc96ba2efaca70a00e210242df18a9fea16107d095a277e742524b3e3a"
    sha256               arm64_tahoe:       "77f7a05bfacab72c55269807e3fa2fe8515c1616b22464de28b34ae6f1bed846"
    sha256               arm64_sequoia:     "fa09fcf565d924faa9cf60632992e80f14c09a7e272f2a04a6f68265d7e869c4"
    sha256 cellar: :any, arm64_linux:       "306dddbf403232130e4ec43f1ef5bbe568c66655eb3a683ecdea73f108cb98a3"
    sha256 cellar: :any, x86_64_linux:      "b415d34e05bd67187ba91275784f14a8da59eec1f465844610056668a5f4ff7d"
  end

  depends_on "pcre2"

  uses_from_macos "bison" => :build
  uses_from_macos "ncurses"

  on_macos do
    depends_on "gettext"
    depends_on "libunistring"
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  conflicts_with "mutt", because: "both install mmdf.5 and mbox.5 man pages"

  deny_network_access!

  def install
    # Remove bundled libraries
    rm_r buildpath/"pcre"

    system "./configure", "--mandir=#{man}",
                          "--with-pcre2-config=#{formula_opt_prefix("pcre2")}/bin/pcre2-config",
                          *std_configure_args
    system "make", "build"
    system "make", "install"
  end

  test do
    system bin/"tin", "-H"
  end
end
