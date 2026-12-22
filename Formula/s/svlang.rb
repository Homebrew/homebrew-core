class Svlang < Formula
  desc "SystemVerilog compiler and language services"
  homepage "https://sv-lang.com/"
  url "https://github.com/MikePopoloski/slang/archive/refs/tags/v12.3.tar.gz"
  sha256 "73d938971bfd8bd08c536077540ce8077250c39185c9b724663cf959990ac071"
  license "MIT"
  head "https://github.com/MikePopoloski/slang.git", branch: "master"

  bottle do
    manifest_sha256 "1a1a2c8dfab371b8e41ca8c100d32f8be45e781954d7f08e8d152896bcca12fd"
    sha256 cellar: :any, arm64_golden_gate: "67f89279ba03ac3f9f0f9e7e59dc65fbb86b46c10693783779124f194aa00fc0"
    sha256 cellar: :any, arm64_tahoe:       "6d60acd536195dcc7f20016d79c8187ae5a1494da2e16a921e3eb3148373250a"
    sha256 cellar: :any, arm64_sequoia:     "edb8e342e4372ff5fa1b904604826df7915432360333ecfc9d369133bfcd168c"
    sha256 cellar: :any, arm64_linux:       "21a02a2c8311ddfc05ece314c4f8af4bf44d4a4177cdecc34fda8648db04ebb5"
    sha256 cellar: :any, x86_64_linux:      "90dd093efb292e5e57f01dce0f9d82a110afe1992f84241f128cb43cfd0732de"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "tomlplusplus" => :build
  depends_on "fmt"
  depends_on "mimalloc"

  uses_from_macos "python" => :build

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1600
  end

  # Needs std::views::join, missing from the macOS 14 SDK's libc++
  fails_with :clang do
    build 1600
    cause "needs std::views::join, missing from the macOS 14 SDK's libc++"
  end

  deny_network_access!

  def install
    args = %w[
      -DBUILD_SHARED_LIBS=ON
      -DHOMEBREW_ALLOW_FETCHCONTENT=ON
      -DFETCHCONTENT_FULLY_DISCONNECTED=ON
      -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=ALWAYS
      -DSLANG_INCLUDE_TESTS=OFF
      -DSLANG_INCLUDE_TOOLS=ON
      -DSLANG_USE_SYSTEM_BOOST=ON
      -DSLANG_USE_SYSTEM_FMT=ON
      -DSLANG_USE_SYSTEM_TOMLPLUSPLUS=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.sv").write <<~SV
      module top;
        initial begin
          $display("Hello, Slang!");
        end
      endmodule
    SV
    system bin/"slang", "test.sv"
  end
end
