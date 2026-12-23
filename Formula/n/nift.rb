class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.20.0.tar.gz"
  sha256 "c96c4aae19ebda28064af181f36458af3b52155ecd35a8bc16070fd4d4f14740"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "34dd8270ea4edb6c88324abba3add47a00c50fc0f7fe0991db7c674183fb720f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b3610fef32fc2b3e37d86d1bd11baaeb226c721dd466c4621d901fca7f57aea9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8fe68418fab7ba7b8dd903c42a30ebdc764f7d4d40e026a0b9d1e91f49ab24ac"
    sha256 cellar: :any,                 arm64_sequoia:     "f0c76737c9ef304e7cd373944c3d6d89f1a5996dd9cbbde5e2091904bb92a0d9"
    sha256 cellar: :any,                 arm64_linux:       "193525d50f4397971a22d72f7002be4d1fc1eda557a8190028fe7c31fd93bf04"
    sha256 cellar: :any,                 x86_64_linux:      "5310cafef489a48e4b906ae6fc35ee55274a462e51277c5f5ad6849b70bab03c"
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
