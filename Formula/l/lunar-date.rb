class LunarDate < Formula
  desc "Chinese lunar date library"
  homepage "https://github.com/yetist/lunar-date"
  url "https://github.com/yetist/lunar-date/releases/download/v3.3.0/lunar-date-3.3.0.tar.xz"
  sha256 "61e4bf03ea990cc2dde15c8ce39cb05a5d4cf2fc01d94adad7d7655e93ec5b2e"
  license "LGPL-2.1-or-later"

  bottle do
    manifest_sha256 "c99cd12565b2919433f2786595fb28015f5835426ce636405ac28e711e09b93d"
    sha256               arm64_golden_gate: "350865c50dc46cbfb5d7576d250b7580ee78afd00eb25966f343c6f7e8c1a339"
    sha256               arm64_tahoe:       "e13f9a12d171f344435b82ff35660064b08415177172f79bc004f9e60c530781"
    sha256               arm64_sequoia:     "37a129aa85353070ccf56b9c788fb4b41bdf44b5567ddfb3df06f65e4d50d652"
    sha256 cellar: :any, arm64_linux:       "1c80fd121791167b934d7828884dab6e3a1a92316705167daf07115e47acac2d"
    sha256 cellar: :any, x86_64_linux:      "799536cf1903c922e32ad0805ed64fe134294a9f0eb87968c3d8d958a9cd007f"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "glib"

  on_macos do
    depends_on "gettext"
  end

  deny_network_access!

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"

    pkgshare.install "tests"

    # Fix missing #include <locale.h> in testing.c
    inreplace pkgshare/"tests/testing.c", "#include <stdlib.h>",
      "#include <stdlib.h>\n#include <locale.h>"
  end

  test do
    pkgconf_flags = shell_output("pkgconf --cflags --libs lunar-date-3.0 gobject-2.0").chomp.split
    system ENV.cc, pkgshare/"tests/testing.c", *pkgconf_flags,
                   "-I#{include}/lunar-date-3.0/lunar-date",
                   "-DTEST_LOCALEDIR=\"#{share}/locale\"",
                   "-L#{lib}", "-o", "testing"
    assert_match "End of date tests", shell_output("#{testpath}/testing")
  end
end
