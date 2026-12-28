class Got < Formula
  desc "Version control system"
  homepage "https://gameoftrees.org/", browsed: "2026-10-17"
  url "https://gameoftrees.org/releases/portable/got-portable-0.133.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/got-portable-0.133.tar.gz"
  sha256 "510dfeeaba4558253eadf313a48285da3ecc3cceaa5ac2ad28089d13da422f0c"
  license "ISC"

  # Since GitHub runners are not able to access the homepage, our Linux build
  # requires FreeBSD mirror to exist before we can bump the version.
  livecheck do
    url "https://raw.githubusercontent.com/freebsd/freebsd-ports/refs/heads/main/devel/got/distinfo"
    regex(/got-portable[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  no_autobump! because: "GitHub runners are not abile to access the homepage or livecheck URL"

  bottle do
    rebuild 1
    manifest_sha256 "f86b7b027f3a3c7cc19221a034c40ecf14c592b642784b8ea29667386840b7c7"
    sha256 arm64_golden_gate: "74b1017f1c9e196d2a6c5c3c1372dcbe8f25e1a79eda8da2af6312d0d0cfdffc"
    sha256 arm64_tahoe:       "879f6f1e0b8896b41c7a3ff68cfc84391c051bf9330ce00966d13671854da8c5"
    sha256 arm64_sequoia:     "495e6927512d20c14231cfed759a6311bddc11727a587ce1ce61355029d21714"
    sha256 arm64_linux:       "f472372f34a436550591d3fc4e1507e739466d70070dce64a508e34a94d5989d"
    sha256 x86_64_linux:      "8dc949ba73e7d4f644a0360dc4226298e774922b6f067f545297d9a591d9b79b"
  end

  depends_on "bison" => :build
  depends_on "pkgconf" => :build
  depends_on "libevent"
  depends_on "libretls"
  depends_on "ncurses"
  depends_on "openssl@4"

  on_linux do
    depends_on "libbsd"
    depends_on "libmd"
    depends_on "libuuid"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # `configure` hardcodes Homebrew's `openssl@3` paths on macOS
    inreplace "configure", "openssl@3", "openssl@4"

    ENV["LIBTLS_CFLAGS"] = "-I#{formula_opt_include("libretls")}"
    ENV["LIBTLS_LIBS"] = "-L#{formula_opt_lib("libretls")} -ltls"
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    ENV["GOT_AUTHOR"] = "Flan Hacker <flan_hacker@openbsd.org>"
    system bin/"gotadmin", "init", "repo.git"
    mkdir "import-dir"
    %w[haunted house].each { |f| touch testpath/"import-dir"/f }
    system bin/"got", "import", "-m", "Initial Commit", "-r", "repo.git", "import-dir"
    system bin/"got", "checkout", "repo.git", "src"
  end
end
