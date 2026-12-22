class Biosig < Formula
  desc "Tools for biomedical signal processing and data conversion"
  homepage "https://biosig.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/biosig/BioSig%20for%20C_C%2B%2B/src/biosig-4.0.6.src.tar.xz"
  sha256 "4988d7804cc90c783335e5d70bdde3a5e2c9497f09e3b134a530b4ddcc7d337c"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(%r{url=.*?/(?:biosig|biosig4c[^-]*?)[._-]v?(\d+(?:\.\d+)+)\.src\.t}i)
  end

  bottle do
    manifest_sha256 "262d433f67837b4774f5f8882fe8a48a20ba2d9323e3566651d1a951a9d8c689"
    sha256 cellar: :any, arm64_golden_gate: "28e3756ff54f75a4de44558e42471783b163fafef7e442a445181ffedb148819"
    sha256 cellar: :any, arm64_tahoe:       "fbdc809d3c240ad0bfe3ae1635a860673e885c317c8dfedc5a02af74f915987c"
    sha256 cellar: :any, arm64_sequoia:     "e3ab7cbf558caa5c8695bac64514e827443dfa6cf066201fcf1a8e1eb2849c8b"
    sha256 cellar: :any, arm64_linux:       "22a9cefd52c4668b571eb79bc2dfe8081abd8a5a89fda1c88b8aaf41da941ec9"
    sha256 cellar: :any, x86_64_linux:      "0eea3cd6478f2e920555b6e18256a5c6541b8b3efd81b25f0375e0e436c4813a"
  end

  depends_on "gawk" => :build
  depends_on "libb64" => :build
  depends_on "dcmtk"
  depends_on "suite-sparse"

  deny_network_access!

  def install
    ENV.append "CXX", "-std=gnu++17"

    # Work around header include order causing issues with `#ifndef isfinite`
    ENV.append "CXXFLAGS", "-include cmath" if DevelopmentTools.clang_build_version >= 1700

    # Fix compile with newer Clang
    ENV.append_to_cflags "-Wno-implicit-function-declaration" if DevelopmentTools.clang_build_version >= 1403

    # `string_isutf8.o` is missing from the libgdf link target
    inreplace "biosig4c++/Makefile.in",
              "gdf.o gdftime.o physicalunits.o getlogin.o",
              "gdf.o gdftime.o physicalunits.o getlogin.o string_isutf8.o"

    # Tools are linked with `$(LD)`, which is `$(CXX) -shared` on macOS, so they become dylibs
    args = OS.mac? ? ["LD=$(CXX)", "SHAREDLIB=-shared"] : []

    system "./configure", "--disable-silent-rules", *std_configure_args
    # Skip the default `biosig4octave` tarball target, which fails to remove the no longer shipped `mexSOPEN.cpp`
    system "make", "lib", "tools", *args
    ENV.deparallelize if OS.mac? && MacOS.version >= :sonoma
    system "make", "install", *args
  end

  test do
    assert_match "usage: save2gdf [OPTIONS] SOURCE DEST", shell_output("#{bin}/save2gdf -h").strip
    assert_match "mV\t4274\t0x10b2\t0.001\tV", shell_output("#{bin}/physicalunits mV").strip
    assert_match "biosig_fhir provides fhir binary template for biosignal data",
                 shell_output("#{bin}/biosig_fhir 2>&1").strip
  end
end
