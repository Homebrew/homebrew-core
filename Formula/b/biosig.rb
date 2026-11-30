class Biosig < Formula
  desc "Tools for biomedical signal processing and data conversion"
  homepage "https://biosig.sourceforge.net/"
  url "https://downloads.sourceforge.net/project/biosig/BioSig%20for%20C_C%2B%2B/src/biosig-4.0.3.src.tar.xz"
  sha256 "e936c477b3aeda9586924e51f06d08c36e104b39f5f3dcc1726986dd99629864"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    regex(%r{url=.*?/(?:biosig|biosig4c[^-]*?)[._-]v?(\d+(?:\.\d+)+)\.src\.t}i)
  end

  bottle do
    manifest_sha256 "5f08efd40fc3629c96afa6819ac7443721082d6e5cde8df8b2641c2178a7700a"
    sha256 cellar: :any, arm64_golden_gate: "1019bebbc8eb3d36ef036574b44ca56b94557e0e78b183b4e57fb3aef34cee49"
    sha256 cellar: :any, arm64_tahoe:       "6c7c6d6f421e755243ab2170468fe29483bbfa4e500e76fcdfaab2643373fe52"
    sha256 cellar: :any, arm64_sequoia:     "ec908d7fe4a9b4bf5d1779b8404c26d58ece10c99c2423050719dd9eb8967346"
    sha256 cellar: :any, arm64_linux:       "53f611098cbbeb7c41818dbd9c81302859fb620c0aadffee6fee30e512379c77"
    sha256 cellar: :any, x86_64_linux:      "39189819fa1adff20fb7d3866e9c7c8c1c74bb89ac986d0fc0e559cb2e0d9290"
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
    system "make", *args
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
