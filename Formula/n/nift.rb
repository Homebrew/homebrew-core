class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.16.0.tar.gz"
  sha256 "7855e1bf0cc0075d6f75600066a26de75920b904125b123e468404aca61666f7"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6eaf86db298156a618f571d6c7d5f52802eacdeaea95014251e30ad0fc9d0947"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9ac7e7e41092ed82fb83990feb430927e552c1f76134fd17cb7cb0ec4b26dcef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "21b336b10ab1f6501a5e70f89b267771b80f67a136f521e6d27ff4892896f235"
    sha256 cellar: :any,                 arm64_sequoia:     "8a2c9fde4b7b1f5cbf2b252782ce86a11d1df096d4ae030d0d21a1cbe2b477b6"
    sha256 cellar: :any,                 arm64_linux:       "317cd95641d2907110592782e620b781267d7ca2b697c7dd02d6adef35619f46"
    sha256 cellar: :any,                 x86_64_linux:      "c12ba62c081999a8f0ba28b61cdbdd412d2c9c64b71ac077752c2fb022b68e8e"
  end

  uses_from_macos "python" => :build

  on_sequoia :or_older do
    depends_on "llvm"

    fails_with :clang do
      cause "floating-point `std::from_chars` requires macOS 26 libc++"
    end
  end

  patch do
    url "https://github.com/nift-dev/nift/commit/e18edb4a6bca80f56b4220934abcd42377e3d841.patch?full_index=1"
    sha256 "f3483a2a4aecd08d438f5906fe482cd081695eddb7d986e77fce35b2460b7b8c"
    type :unofficial
    resolves "https://github.com/nift-dev/nift/pull/5"
  end

  patch do
    url "https://github.com/nift-dev/nift/commit/ce276b55b21d2c5c7dfaae399f25bcf3c6300138.patch?full_index=1"
    sha256 "96c5258bbcc3fdc1bedce919f0c4fa83ae254607073829b1b5188aff96868c8c"
    type :unofficial
    resolves "https://github.com/nift-dev/nift/pull/6"
  end

  deny_network_access!

  def install
    if OS.mac? && MacOS.version <= :sequoia
      # Link LLVM's libc++ as the system one lacks floating-point `std::from_chars` before macOS 26
      ENV.prepend_path "HOMEBREW_LIBRARY_PATHS", formula_opt_lib("llvm")/"c++"
      inreplace "Makefile", /^CXXFLAGS \?= /, "\\0-D_LIBCPP_DISABLE_AVAILABILITY "
    end

    system "make"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    system bin/"nift", "init", "--ext=.html"
    assert_path_exists testpath/"public/index.html"
  end
end
