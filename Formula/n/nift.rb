class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.17.0.tar.gz"
  sha256 "a5497454c93cd64ac4f5f0b112cf7e9c2463ce2982d92fad415f28d92825b3ec"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "70439c0e456e75555b5f87cb074a52c2ab8fb50f9d815f25440cb43500cd36ca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a0e72c83928b92af4939f9d0937a4299d545edee2622b17b7394cfcc760453d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d6e669500bae6b021daf14e2b6a7121b09902003d9edb81f63a0a0acf8c6ac2a"
    sha256 cellar: :any,                 arm64_sequoia:     "bd44f2623333aa2958abb7ba158122ebc7e9719f15cc4e9ce230ed7acd2588a1"
    sha256 cellar: :any,                 arm64_linux:       "4814c21bbeb64e2c98cc93c47430d008710b65c0e9bb03369f8839f19d7c510d"
    sha256 cellar: :any,                 x86_64_linux:      "ad6d8e6da33b3cea4f061503f637cb00d8ad0327674b24eb8afe446e4c9bde55"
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
