class Luau < Formula
  desc "Fast, safe, gradually typed embeddable scripting language derived from Lua"
  homepage "https://luau.org"
  url "https://github.com/luau-lang/luau/archive/refs/tags/0.749.tar.gz"
  sha256 "ba0305786382ea428a79cf6db3a89fef7ae56e129e188cd7d0d791949c21f031"
  license "MIT"
  version_scheme 1
  head "https://github.com/luau-lang/luau.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e7742c9db492283264d793b7ee50070d588a1e5cc8d0b38cff18177f4302039a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8a6b764490f392eee80d89b92778d7e3a2261756981e4b47d25ab67aafc4339c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b61eec8f7847910d4e99398f7af9ce000bb0b6486a4db0ee33dcd710829b4c06"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df25824cfed449852d13f9c8189d083f827a5ae69ffb6646c9b73ada9c49ef09"
    sha256 cellar: :any,                 arm64_linux:       "085658f262ac028110f7ef71d1eabcd415fb95fd230d94b12aba5ac5ed1483b4"
    sha256 cellar: :any,                 x86_64_linux:      "aaf818f2727c3f5fe2d7d4af815d3e365717768164adc9c62d32eaaa39f3e2c4"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DLUAU_BUILD_TESTS=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    bin.install %w[
      build/luau
      build/luau-analyze
      build/luau-ast
      build/luau-compile
      build/luau-reduce
    ]
  end

  test do
    (testpath/"test.lua").write "print ('Homebrew is awesome!')\n"
    assert_match "Homebrew is awesome!", shell_output("#{bin}/luau test.lua")
  end
end
