class Yosys < Formula
  desc "Framework for Verilog RTL synthesis"
  homepage "https://yosyshq.net/yosys/"
  url "https://github.com/YosysHQ/yosys/releases/download/v0.72/yosys.tar.gz"
  sha256 "cd12688be4b32e19eb81f0c25d13e2b9a45bac29476da4f568f97cd2e68b8c9c"
  license "ISC"
  compatibility_version 1
  head "https://github.com/YosysHQ/yosys.git", branch: "main"

  bottle do
    manifest_sha256 "c80bea3546a4374b528960be08aaf7ce421c0fa08d307d3359e42a27c6468dd0"
    sha256 arm64_golden_gate: "828d8b27f3582015648ed33d585b02917155f04d2f7b3773dd938612244ea255"
    sha256 arm64_tahoe:       "11b2a4a74c4491b4e4a894f69c18a1271841188ae23cbbadc8ddfcffe6b06885"
    sha256 arm64_sequoia:     "6b20279d7fa7ef7b20d5643fcedea525123c6c72b7185578a92b6e07e5bccafd"
    sha256 arm64_linux:       "499f45849348f472925b003d790f7635bbcf650ca363b05b07963fe7abb45d2b"
    sha256 x86_64_linux:      "900a8893cedee73061c57c2a1338557d9b619819e3a337c7b964804f6ee5df7f"
  end

  depends_on "bison" => :build
  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "flex" => :build
  depends_on "pkgconf" => :build
  depends_on "fmt"
  depends_on "libtommath"
  depends_on "readline"
  depends_on "tcl-tk"
  depends_on "tomlplusplus"

  uses_from_macos "libffi"
  uses_from_macos "python"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Avoid shim reference
    inreplace ["cmake/YosysVersion.cmake", "cmake/YosysConfigScript.cmake"],
              "${CMAKE_CXX_COMPILER}", ENV.cxx

    args = %w[
      -DYOSYS_WITHOUT_EDITLINE=ON
      -DYOSYS_WITHOUT_SLANG=ON
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"yosys", "-p", "hierarchy; proc; opt; techmap; opt;", "-o", "synth.v", pkgshare/"adff2dff.v"
  end
end
