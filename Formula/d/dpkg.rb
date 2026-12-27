class Dpkg < Formula
  desc "Debian package management system"
  homepage "https://wiki.debian.org/Teams/Dpkg"
  # Please use a mirror as the primary URL as the
  # dpkg site removes tarballs regularly which means we get issues
  # unnecessarily and older versions of the formula are broken.
  url "https://deb.debian.org/debian/pool/main/d/dpkg/dpkg_1.23.12.tar.xz"
  sha256 "829e7a454f61232b33372c1564b803ab16cfc98e08bd2ec1e2b94bdb1fb97502"
  license "GPL-2.0-or-later"
  compatibility_version 1

  livecheck do
    url "https://deb.debian.org/debian/pool/main/d/dpkg/"
    regex(/href=.*?dpkg[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "f9ab6aa338eb47d5d63e04bef5ab9dadcd59e41d99677358546ec97aa3819df2"
    sha256 arm64_golden_gate: "8ad3cb94c3a92643cfe9d7594bd38e422b8ddbe9c17f7d9efcbb461c84b7f80b"
    sha256 arm64_tahoe:       "d3e5e0a5320a78b8fe8c8746980c36cd8ff155af4281a13223fd1f344815e9de"
    sha256 arm64_sequoia:     "6aa0a8ddd503d61c6da079b8fa88d01b8c8b989a919f876c097eabf182384e4c"
    sha256 arm64_linux:       "19df9cdda75e445fa161380763f9d02b613f2cfd7c72b1bf5c877c372a15dd6c"
    sha256 x86_64_linux:      "6c27816d0af358db4b71e486ccb41a7b86ea2f7c520f039c718ccb27187cac2a"
  end

  depends_on "gettext" => :build
  depends_on "pkgconf" => :build
  depends_on "po4a" => :build
  depends_on "gnu-tar"
  depends_on "gpatch"
  depends_on "libmd" # for md5.h
  depends_on "perl" # perl >= 5.36.0
  depends_on "xz" # For LZMA
  depends_on "zstd"

  uses_from_macos "bzip2"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    keg_only "it conflicts with system dpkg"

    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # We need to specify a recent gnutar, otherwise various dpkg C programs will
    # use the system "tar", which will fail because it lacks certain switches.
    ENV["TAR"] = formula_opt_bin("gnu-tar")/(OS.mac? ? "gtar" : "tar")

    # Since 1.18.24 dpkg mandates the use of GNU patch to prevent occurrences
    # of the CVE-2017-8283 vulnerability.
    # https://www.openwall.com/lists/oss-security/2017/04/20/2
    ENV["PATCH"] = formula_opt_bin("gpatch")/(OS.mac? ? "gpatch" : "patch")

    # Theoretically, we could reinsert a patch here submitted upstream previously
    # but the check for PERL_LIB remains in place and incompatible with Homebrew.
    # Using an env and scripting is a solution less likely to break over time.
    # Both variables need to be set. One is compile-time, the other run-time.
    ENV["PERL_LIBDIR"] = libexec/"lib/perl5"
    ENV.prepend_create_path "PERL5LIB", libexec/"lib/perl5"

    system "./configure", "--disable-dselect",
                          "--disable-silent-rules",
                          "--disable-start-stop-daemon",
                          "--sysconfdir=#{etc}",
                          "--localstatedir=#{var}",
                          *std_configure_args(prefix: libexec)
    system "make"
    system "make", "install"

    bin.install Dir[libexec/"bin/*"]
    man.install Dir[libexec/"share/man/*"]
    (lib/"pkgconfig").install_symlink Dir[libexec/"lib/pkgconfig/*.pc"]
    bin.env_script_all_files(libexec/"bin", PERL5LIB: ENV["PERL5LIB"])

    (buildpath/"dummy").write "Vendor: dummy\n"
    (pkgetc/"origins").install "dummy"
    (pkgetc/"origins").install_symlink "dummy" => "default"
    (var/"lib/dpkg").mkpath
    (var/"log").mkpath
  end

  def caveats
    <<~EOS
      This installation of dpkg is not configured to install software, so
      commands such as `dpkg -i`, `dpkg --configure` will fail.
    EOS
  end

  test do
    # Do not remove the empty line from the end of the control file
    # All deb control files MUST end with an empty line
    (testpath/"test/data/homebrew.txt").write "brew"
    (testpath/"test/DEBIAN/control").write <<~EOS
      Package: test
      Version: 1.40.99
      Architecture: amd64
      Description: I am a test
      Maintainer: Dpkg Developers <test@test.org>

    EOS
    system bin/"dpkg", "-b", testpath/"test", "test.deb"
    assert_path_exists testpath/"test.deb"

    rm_r("test")
    system bin/"dpkg", "-x", "test.deb", testpath
    assert_path_exists testpath/"data/homebrew.txt"
  end
end
