class Biosig < Formula
  desc "Tools for biomedical signal processing and data conversion"
  homepage "https://biosig.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/biosig/BioSig%20for%20C_C%2B%2B/src/biosig-4.0.7.src.tar.xz"
  sha256 "44ebe9f9b79e897a524b24bc58e1cf89032f68c65b2799eaa58e01de5a8f389c"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(%r{url=.*?/(?:biosig|biosig4c[^-]*?)[._-]v?(\d+(?:\.\d+)+)\.src\.t}i)
  end

  bottle do
    manifest_sha256 "c0c27e3c3aefac5929677aad96764f8670eb86860cef70d741ba8aa90df71579"
    sha256 cellar: :any, arm64_golden_gate: "801a9e5fc062dc2097a9322e899856317b0ff3bb4e81a60bc1ec207eb491aa4a"
    sha256 cellar: :any, arm64_tahoe:       "16b95e33b03e5326dcb5b647cfc630cc7f410a0715ea5505542378cb58b0cfe3"
    sha256 cellar: :any, arm64_sequoia:     "638b7b7c1859bdf19e4a22896925aa3819e8ad01717c66a1368010a6681c820f"
    sha256 cellar: :any, arm64_linux:       "fba06a28311af7853e46b696d11baf3d9dbb40d6e7eab51632d023668e47d0a7"
    sha256 cellar: :any, x86_64_linux:      "3a5cc1d0337c78b0bbfddb3957a1a214f1103885f29d8f63b839afe2ba883d31"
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
