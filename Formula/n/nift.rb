class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.25.0.tar.gz"
  sha256 "4abf0f662c0ae31ebf0a190ecb57655bd2c5ecdd1cdd07aa35f1bb2025a9d30b"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "89241d41df6d492973ea3a455fae6b499d949e7d983fa19326d0db966f9fff0d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6c3f5bce42062e808b692fb355e71ef013df7e825a753363ce556f4d1f309862"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ecb0c1f7e0da777030c08f7cbea3dc97d314f324ecd2c9f4e90baf610cc935bf"
    sha256 cellar: :any,                 arm64_sequoia:     "10bff7ceec428a3d104f6a120b68c748cc6dc507a582d6f21338aa19d40449df"
    sha256 cellar: :any,                 arm64_linux:       "be8fa18efb381e5e9bdc63d930f301062266b7e96812d0946d69eeb25ca918c6"
    sha256 cellar: :any,                 x86_64_linux:      "b97c93bf00e6fa712ea9d8ad6ddf26f8e2698b15f63ce852cbae244f3855f913"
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
