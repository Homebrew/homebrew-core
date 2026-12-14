class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.14.0.tar.gz"
  sha256 "424b9ec8cf5d3b2e3574a901a38f0ac135776db762167528e928b8d5fde74767"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7256901bb0509a10313df5475daf54b24bf023cd30b84d35ad0628b0c78fcff2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b8d3259358f4b1f0d8ae5ac38909a44aa0c27f6dfb1daf06947a0c42e6c6da26"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a5f35667d5b9cbaceb7d9628895933b07124d8859218cc4fbae25c6ec541c2a"
    sha256 cellar: :any,                 arm64_sequoia:     "48ff2cccb66236521e02155930a461ae0aff35706c8d115dab11b330734823c5"
    sha256 cellar: :any,                 arm64_linux:       "131328ae3852da2b5e6113513314e8c5d9de081bd6a89c5d1deca22a6ccf1f5a"
    sha256 cellar: :any,                 x86_64_linux:      "b8f87f11cdc8bc4bab97d147add662d1aa4489416af7ca536361554e8d05afbb"
  end

  uses_from_macos "python" => :build

  on_sequoia :or_older do
    depends_on "llvm"

    fails_with :clang do
      cause "floating-point `std::from_chars` requires macOS 26 libc++"
    end
  end

  patch do
    url "https://github.com/nift-dev/nift/commit/ca04565f20c8c8b0b4c2e1f4707c485f6904369d.patch?full_index=1"
    sha256 "935243c8885c69d194750b8657b096d0578184a87d4e855f08a622cf1f672094"
    type :unofficial
    resolves "https://github.com/nift-dev/nift/pull/4"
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
