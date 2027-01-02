class Snort < Formula
  desc "Flexible Network Intrusion Detection System"
  homepage "https://www.snort.org"
  url "https://github.com/snort3/snort3/archive/refs/tags/3.13.3.0.tar.gz"
  sha256 "4fd9c7a7b5c9a705d6026c9819f18d51220ed9b72debb3e1dd6163c805b3c992"
  license "GPL-2.0-only"
  revision 1
  head "https://github.com/snort3/snort3.git", branch: "master"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0268e8f86f28ae8b3bd180bfa4f56b8360dd5fe521c386b8de251d2eb2e7e1a1"
    sha256 cellar: :any, arm64_golden_gate: "b588cde68d0db0a57b8c55ee0161cb81f15161616be36d8b3c93d5574115edd1"
    sha256 cellar: :any, arm64_tahoe:       "afabbfc732e52c07b8c2eda43c33cee8b79ee986c58561c3f2c8b2cac5945160"
    sha256 cellar: :any, arm64_sequoia:     "c414fb7098a68d7283d9bc245dc8705091a730900992aae9239426514b7a31fa"
    sha256 cellar: :any, arm64_linux:       "fa8aa052a38fea7957d6898a92282134de4e5e488ee6ba01aafb0c5698b8869a"
    sha256 cellar: :any, x86_64_linux:      "c058cd25b15c07861ab0b228b479053096f27c555e0222b892629fec0b347512"
  end

  depends_on "cmake" => :build
  depends_on "flex" => :build # need flex>=2.6.0
  depends_on "pkgconf" => :build
  depends_on "daq"
  depends_on "hwloc"
  depends_on "jemalloc"
  depends_on "libdnet"
  depends_on "libpcap" # macOS version segfaults
  depends_on "luajit"
  depends_on "openssl@4"
  depends_on "pcre2"
  depends_on "vectorscan"
  depends_on "xz" # for lzma.h

  on_linux do
    depends_on "libunwind"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # These flags are not needed for LuaJIT 2.1 (Ref: https://luajit.org/install.html).
    # On Apple ARM, building with flags results in broken binaries and they need to be removed.
    inreplace "cmake/FindLuaJIT.cmake", " -pagezero_size 10000 -image_base 100000000\"", "\""

    # https://github.com/snort3/snort3/pull/370
    inreplace "src/actions/actions_module.h", "#include <vector>", "#include <vector>\n#include <array>"

    args = ["-DENABLE_JEMALLOC=ON"]
    # macOS libunwind lacks `unw_strerror` used by new backtrace.cc
    args << "-DCMAKE_DISABLE_FIND_PACKAGE_Libunwind=ON" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  def caveats
    <<~EOS
      For snort to be functional, you need to update the permissions for /dev/bpf*
      so that they can be read by non-root users.  This can be done manually using:
          sudo chmod o+r /dev/bpf*
      or you could create a startup item to do this for you.
    EOS
  end

  test do
    assert_match "Version #{version}", shell_output("#{bin}/snort -V")
  end
end
