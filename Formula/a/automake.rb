class Automake < Formula
  desc "Tool for generating GNU Standards-compliant Makefiles"
  homepage "https://www.gnu.org/software/automake/"
  url "https://ftpmirror.gnu.org/automake/automake-1.20.tar.xz"
  mirror "https://ftp.gnu.org/gnu/automake/automake-1.20.tar.xz"
  sha256 "f6f34dad4cbe395715762b0710f7c511e39bd5cf777e6b95818ccbecf7714248"
  license "GPL-3.0-or-later"
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "c5694546c8b519327769c3d3d20182b76aa32edda5f597cf309869c3757e8796"
    sha256 cellar: :any_skip_relocation, all: "1636f55e252110709cdfae205bc45824a69471146dc1984b93f255db795a74a3"
  end

  depends_on "autoconf"

  deny_network_access!

  def install
    # Use a versioned perl so the shebang is relocated to `@@HOMEBREW_PERL@@`
    # like on Linux, and match Linux's configure shell, for an `:all` bottle.
    ENV["PERL"] = "/usr/bin/perl#{MacOS.preferred_perl_version}" if OS.mac?
    ENV["CONFIG_SHELL"] = "/bin/bash"

    # We specify `HOMEBREW_PREFIX` so that aclocal is compiled with the
    # correct system value for acdir (`HOMEBREW_PREFIX/share/aclocal`)
    # We also patch `configure` so that the normal installation prefix
    # is used when we call `make install`
    inreplace "configure", "${datadir}", "${datarootdir}"
    system "./configure", "--sysconfdir=#{etc}",
                          "--localstatedir=#{var}",
                          "--datarootdir=#{share}",
                          "--datadir=#{HOMEBREW_PREFIX}/share",
                          *std_configure_args
    system "make", "install"

    # Use dirlist to add common search dirs for aclocal
    (share/"aclocal/dirlist").write <<~EOS
      /usr/share/aclocal
    EOS
  end

  test do
    # Check that the compiled system value for acdir does not use automake's versioned path
    assert_equal "#{HOMEBREW_PREFIX}/share/aclocal", shell_output("#{bin}/aclocal --print-ac-dir").chomp

    (testpath/"test.c").write <<~C
      int main() { return 0; }
    C
    (testpath/"configure.ac").write <<~M4
      AC_INIT(test, 1.0)
      AM_INIT_AUTOMAKE
      AC_PROG_CC
      AC_CONFIG_FILES(Makefile)
      AC_OUTPUT
    M4
    (testpath/"Makefile.am").write <<~MAKE
      bin_PROGRAMS = test
      test_SOURCES = test.c
    MAKE
    system bin/"aclocal"
    system bin/"automake", "--add-missing", "--foreign"
    system "autoconf"
    system "./configure"
    system "make"
    system "./test"
  end
end
