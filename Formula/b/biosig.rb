class Biosig < Formula
  desc "Tools for biomedical signal processing and data conversion"
  homepage "https://biosig.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/biosig/BioSig%20for%20C_C%2B%2B/src/biosig-4.0.5.src.tar.xz"
  sha256 "ff3467c823df711602ad79a556b8d00620e0bbd571fe498afb6a2624a279f640"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(%r{url=.*?/(?:biosig|biosig4c[^-]*?)[._-]v?(\d+(?:\.\d+)+)\.src\.t}i)
  end

  bottle do
    manifest_sha256 "faa5b217d27f1e3e7617e0cf741a29d59c0613b74d2969674f56d7581e212c37"
    sha256 cellar: :any, arm64_golden_gate: "c87c00601aa1f62525a70443a76d3db5148ba623dbde1844f146b34b66d99b73"
    sha256 cellar: :any, arm64_tahoe:       "e9fb1768b2a2cf14b1ea3e1cba7859c6ad579e63c74b3f7c5c5055098af6b223"
    sha256 cellar: :any, arm64_sequoia:     "24b897da4c9476de644a273a520f1e481541386524965cc821e8369a643227bb"
    sha256 cellar: :any, arm64_linux:       "267f5cff061b68e8908903abf610d8993081729b7c710c2434764f49c896693a"
    sha256 cellar: :any, x86_64_linux:      "3165357d3e540d6569e04656da1b7f54978b4a72d4e139085ca6c1430a33b7d9"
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
