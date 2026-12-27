class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.21.0.tar.gz"
  sha256 "5e71221762dee525ec1009ba5af8b9bb9a628b3bdce02a051e375c8c8139d0b9"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "79b86291d2fd34ce9ef9f25e1b43dbf4c7cd20bd475918d6bf13e05d6d1ce1da"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5816af523689bd8537178823b0b6d8a979a084b6373d10c482d98d1697d9e7e5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1fdffcd3f3328b9982eda4bccaadb167e2a4c2531839fde8c9bebd00aa38556a"
    sha256 cellar: :any,                 arm64_sequoia:     "50cae3a63e4217c622a83640ffbded93e577c903b392a167a2fb8963408e6a99"
    sha256 cellar: :any,                 arm64_linux:       "6d660657089ddd558a08c7ea0c12756e30b2b420dd832c145231b4fee56f1e43"
    sha256 cellar: :any,                 x86_64_linux:      "42101dd0effadb2e2031f941f6532cb34e14948f30bc5989af622021e08ea4b8"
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
