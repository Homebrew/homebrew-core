class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.15.0.tar.gz"
  sha256 "22717403d835b397d819763aa3b8b26575234ae5e0ffd4397213c1664c3d1962"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "77d811a12c2a2993d5bacbc2522f5518c4c0f76567428d43d8d004c038bd18b6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ad669c70f98f44491bd81065d3864f9b8b2f0bb919d60a85673d264c1c3007c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f48525131bfe344f9769fe08d829199d14ebce2f60738101f0009b582f025484"
    sha256 cellar: :any,                 arm64_sequoia:     "430b1504c421bfee4ebeb1014b7989e2140b17912e27bd6ccaf725c6a0d9c502"
    sha256 cellar: :any,                 arm64_linux:       "8df95b815427466616a68fcd13c4655559c00e7da25b63a36ebc54cf159c2d79"
    sha256 cellar: :any,                 x86_64_linux:      "4c57b30a811803defe87decbd1a651f1894750d50ba5f81ec3d604967f7f5fbb"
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
