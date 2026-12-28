class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.24.0.tar.gz"
  sha256 "906de70a18d2c1d899ce500e976ab9649fe1c3987db89771dbc355e6a371dea0"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "2f9de6925090ce63995db5f4a9a3f53b7e925d4eb48d56c05cac161b63f875d6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2286e5fe753fe7a05e13f61d2e291eb155b9fabaeb14fef2bbbaf67a7cfaabb5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "140c1d0f530e95521f91a91a9bc6fb5bcfbb97e8132e857bf8568ac652d7ec30"
    sha256 cellar: :any,                 arm64_sequoia:     "cdbd2e7755c74bb3653691b5460b74a2ff5e07b03744db6faf1a70992d2fe719"
    sha256 cellar: :any,                 arm64_linux:       "1e6d566d3f13b0a9ba18eaa61118ca77093645ac0f36e0e16915c523e7c6d520"
    sha256 cellar: :any,                 x86_64_linux:      "e7ab0765fe01fed8fdd868e31ea943ee32f67e450e8ceebdb9266767c5ac0bcb"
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
