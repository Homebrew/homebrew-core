class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.19.0.tar.gz"
  sha256 "c196b2da6dc887385d47d38945471f58077c4338f09156668cda71bfac3671ed"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "971266d995bb8fbd35924cf2b9f516244d3f60032f765693f52e6d7bcad497bc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d175dbfb81b2c5fa3336f5c101aaee91b31b0886d5b1e5e3370c6b7bab7d3bc9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9baadb619da521991f879de4275ba3466e50c434b00db3f8f235612dd93a8141"
    sha256 cellar: :any,                 arm64_sequoia:     "c8559319a671183aeab6d515a7799bf134029d3662850cf46bd4b219600a0989"
    sha256 cellar: :any,                 arm64_linux:       "64b28d63519eb703cb619930de662683a2a87d24d2ddc0ae5f1ceca9e0ef20d8"
    sha256 cellar: :any,                 x86_64_linux:      "64fb44f76a55c401f60d7a56c16b63dc28912f95a9604fd77a1e49c4c54b6f2e"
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
