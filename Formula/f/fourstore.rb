class Fourstore < Formula
  desc "Efficient, stable RDF database"
  homepage "https://4store.github.io"
  url "https://github.com/4store/4store/archive/refs/tags/v1.1.7.tar.gz"
  sha256 "e511f1adb094e2506545d4773a6005a462f6b4532731e91f1115b038ab25a8f0"
  license "GPL-3.0-or-later"

  bottle do
    rebuild 3
    manifest_sha256 "2481296c6c26989860611deb246defa3901b816bec436f43cb6bd16fb7edfc94"
    sha256 arm64_golden_gate: "d82ee27844540be029a668e4dc65833833f084821e7a72ea05b12c1b5f348b9c"
    sha256 arm64_tahoe:       "bb03f3ec1dbefae433d13dd8e4cf457eb79b6e7ed5546cd5f8785667d9119c58"
    sha256 arm64_sequoia:     "144b7b1025c177ddddf6bbe9c0cbd7e70290706a8fd69eb78a44d0120037f926"
    sha256 arm64_linux:       "03c7a46303f10c3328c0b562645e632e758b576637a153001747c536ca6d47b6"
    sha256 x86_64_linux:      "6ab3fdd155d0953194f31a7e64591329cd9bd728bc9e71559ff115da6931bab6"
  end

  # Last release on 2024-05-10 and needs EOL `pcre`
  deprecate! date: "2026-01-12", because: "needs EOL `pcre`"
  disable! date: "2027-01-12", because: "needs EOL `pcre`"

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
  depends_on "pkgconf" => :build

  depends_on "glib"
  depends_on "pcre" # https://github.com/4store/4store/issues/167
  depends_on "raptor"
  depends_on "rasqal"
  depends_on "readline"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "libuuid"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Work around failure from GCC 10+ using default of `-fno-common`
    # /usr/bin/ld: query.o:(.bss+0x0): multiple definition of `rasqal_mutex'
    ENV.append_to_cflags "-fcommon" if OS.linux?
    # Upstream issue https://github.com/4store/4store/issues/138
    # Otherwise .git directory is needed
    (buildpath/".version").write version.to_s

    system "./autogen.sh"
    system "./configure", "--with-storage-path=#{var}/fourstore",
                          "--sysconfdir=#{pkgetc}",
                          *std_configure_args
    system "make", "install"

    (var/"fourstore").mkpath
  end

  def caveats
    <<~EOS
      Databases will be created at #{var}/fourstore.

      Create and start up a database:
          4s-backend-setup mydb
          4s-backend mydb

      Load RDF data:
          4s-import mydb datafile.rdf

      Start up HTTP SPARQL server without daemonizing:
          4s-httpd -p 8000 -D mydb

      See https://4store.danielknoell.de/trac/wiki/Documentation/ for more information.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/4s-admin --version")
  end
end
