class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.18.0.tar.gz"
  sha256 "a1c9846593bbe3856c407f6271b13474ac4add22c07bd3fb290f777fca2f18a6"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "a73bc474c247a08d4f5258b830e49cefbab505dbdcf483b48e61db72db268819"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1b346ea39327c5964b283fb9e71127a612e814815c38dfc3e30820392fc535ee"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "be39dd0f20930e1b5d0a78f308702707d2061894bb4552d205027a7f96f7b0c8"
    sha256 cellar: :any,                 arm64_sequoia:     "0fbd1f9ce6d2a658564b3f24a9a81a5fc6bd807ade81ae69c4ea6ab68c338902"
    sha256 cellar: :any,                 arm64_linux:       "89ef9a07d0a773e97a58cdc76781e0fc319e172d433edb14f2d2fceef8396e51"
    sha256 cellar: :any,                 x86_64_linux:      "c13eec4a604c32105c54b4fc72df512a9f84b6165fe3814a55a744594e25368b"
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
