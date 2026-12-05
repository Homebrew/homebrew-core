class Nift < Formula
  desc "Fast dependency-aware website generator"
  homepage "https://nift.dev/"
  url "https://github.com/nift-dev/nift/archive/refs/tags/v4.13.0.tar.gz"
  sha256 "aab733d9dccc612e461906804390c52e6bf8821008ec4af12a7e9ba3b57dc61c"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "314bbd02ecbcffbdacae467cdebb800c2654fcaee4ad7cb3c37e9019e3f43d24"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "da204ee2d203fa2a882cf531e6af196f654fae1113adeeeca06b817f986baac5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c2a81e0e9a451e74d844a7b317998047cc76db5942167bee71979ea17659ed5d"
    sha256 cellar: :any,                 arm64_sequoia:     "9487545d81101503099ecda686dc42cd941a0580a894f6141ba1614819769968"
    sha256 cellar: :any,                 arm64_linux:       "62a74aaa4ca3a9e81596a8f633c01aa51772602bb8b196ea8890835c2505af85"
    sha256 cellar: :any,                 x86_64_linux:      "79cfa56ab173bb9bb8926f27480b33cddeb8e33f8681975491ae488e2b4747be"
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
