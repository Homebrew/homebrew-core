class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.22.0.tar.gz"
  sha256 "2f55bc30994750d838d937cf110cc2bec6da27f874e49dcd13e5fb066b0af202"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4b866fc83ad916bb690e34584b9d2ca2bce8e2a417cf11c52f662a8ba6bfc92d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "315104dc4b0e28da80d6220d45c31b8b9d7477e044b1d049f97ab222546a682d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4289c08f373e7000a21a45f17f26d16639ee899f7e23becf85e2744c7a2ddc62"
    sha256 cellar: :any,                 arm64_sequoia:     "3908ca9d16ec969e1a6f02d0b6d480790ee998625e5f64bf4bff947a9fa38e8b"
    sha256 cellar: :any,                 arm64_linux:       "901b23151e936aba14fba8c1708d589bb75080e50cd7c790c78f0b62c14ada93"
    sha256 cellar: :any,                 x86_64_linux:      "c1a0a53de781df2feac3f578630e5fb50eb653f46132f0d00dff7870d5d7243f"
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
