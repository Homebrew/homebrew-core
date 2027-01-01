class Apngasm < Formula
  desc "Next generation of apngasm, the APNG assembler"
  homepage "https://github.com/apngasm/apngasm"
  url "https://github.com/apngasm/apngasm/archive/refs/tags/3.1.10.tar.gz"
  sha256 "8171e2c1d37ab231a2061320cb1e5d15cee37642e3ce78e8ab0b8dfc45b80f6c"
  license "Zlib"
  revision 23
  head "https://github.com/apngasm/apngasm.git", branch: "master"

  bottle do
    manifest_sha256 "0fafa9e51505f119d2b25758b484eac04c7d2097ff4a82cf055d3f57b4caf1b4"
    sha256 cellar: :any, arm64_golden_gate: "7e5b2a6a2e68e95d089002fd5d06b4034b9812d7a5585ca2c4e2295065618398"
    sha256 cellar: :any, arm64_tahoe:       "c026d62e2d38934ca5d82ec8601b00a0d85d0cc3a2078c9d536cd4f788e9dec8"
    sha256 cellar: :any, arm64_sequoia:     "ae96502fdef334836095aab486f86d8e56bd921c28aa0b0cbc6ea89f3aea021c"
    sha256 cellar: :any, arm64_linux:       "3116b574e6a94cfb545ce4f955648473f97217ce15b5c2e707fac65ce7657eb8"
    sha256 cellar: :any, x86_64_linux:      "2a2e20de2f5601e16f972da27a8cd6026fa0fd5f20871ca223b2e563f0e969f4"
  end

  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "icu4c@79"
  depends_on "libpng"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  fails_with :gcc do
    version "7"
    cause "Requires C++17 filesystem"
  end

  # Fix build with Boost 1.89.0, pr ref: https://github.com/apngasm/apngasm/pull/111
  patch do
    url "https://github.com/apngasm/apngasm/commit/7bf77bdefd348c629f650e2a5102a26ab6bee7b8.patch?full_index=1"
    sha256 "cbb9d679c5d46424bb00962481903f12b8b0e943dfdc98910ad05af7c7dacf5b"
    type :unofficial
    resolves "https://github.com/apngasm/apngasm/pull/111"
  end

  deny_network_access!

  def install
    inreplace "cli/CMakeLists.txt", "${CMAKE_INSTALL_PREFIX}/man/man1",
                                    "${CMAKE_INSTALL_PREFIX}/share/man/man1"
    ENV.deparallelize # Build error: ld: library not found for -lapngasm

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args, "-DCMAKE_INSTALL_RPATH=#{rpath}"
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (pkgshare/"test").install "test/samples"
  end

  test do
    system bin/"apngasm", pkgshare/"test/samples/clock*.png"
  end
end
