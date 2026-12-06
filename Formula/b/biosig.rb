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
    manifest_sha256 "5ef20ac882b3eff10c1878c37a6d4e1c4aea588783defa2c956edf0de9fb195a"
    sha256 cellar: :any, arm64_golden_gate: "bb5cc71d201f1b66658d7e5b37fa88014322ed5d912d32b231f11c644f5d9131"
    sha256 cellar: :any, arm64_tahoe:       "ce04abc2b0d04a0f38e9e107b08c37e2caa2cca1186f7240c85c316118610752"
    sha256 cellar: :any, arm64_sequoia:     "112b434671d61699a4a0dd152f741db5cd2a92db2e3d931c66d48274bc0bf33d"
    sha256 cellar: :any, arm64_linux:       "4c787846116795039e7246f2f4b52e9a93e7bbb266bedd84f7282787d446bbbc"
    sha256 cellar: :any, x86_64_linux:      "c6097437880ed80a51bfcf57c409747662a869c8d21245148769386e2fefafb8"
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
