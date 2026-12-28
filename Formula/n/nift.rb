class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.23.0.tar.gz"
  sha256 "9df33300d198ae783b9ee8d0cc12a8aa5126c78bc81ceb502b1c4c96ecdc3ddd"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ac4737f26dfe739b34d94b03b037c48f9d190bf3e5a17fb6135c97781a944e5c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c04868fd243bc50218d5f06fb4e2e2668ced9a2e95de573c89592f4519060426"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b509313b23c70e1f471e7ac6b92cf9171c143d7a421870a1c631862f5a388f6f"
    sha256 cellar: :any,                 arm64_sequoia:     "9e7dccf9c9d8311e21556805256b423fc9f3db0c425bd2cca4127e36f757eecf"
    sha256 cellar: :any,                 arm64_linux:       "7f7dc7509fff7c963bf94bdfdd8aa955b7ad2f2e68ccff6c8990a614701ae5a0"
    sha256 cellar: :any,                 x86_64_linux:      "5957af7a729c67c5f1c60e48dda20037c9d44b4cc536472575e29397f14682a5"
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
