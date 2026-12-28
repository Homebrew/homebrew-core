class Alive2 < Formula
  desc "Automatic verification of LLVM optimizations"
  homepage "https://github.com/AliveToolkit/alive2"
  url "https://github.com/AliveToolkit/alive2.git",
      tag:      "v23.0",
      revision: "a68009c9e81575bdcc249d3cc534514a76112221"
  license "MIT"
  head "https://github.com/AliveToolkit/alive2.git", branch: "master"

  bottle do
    manifest_sha256 "a6931f5db23c917690a9754a9ab3ad844dfa0a22ff7c8e2252de8cb712ad026f"
    sha256 cellar: :any, arm64_golden_gate: "98a3d9f8bb89b0a89c9cc9f83b2558c121cb275dcf3af664850fcffe4324a6d6"
    sha256 cellar: :any, arm64_tahoe:       "6869ceeb7dc7d0dfab15ff7a055cca37d250d886e30ad15e60bceec15cd74f0d"
    sha256 cellar: :any, arm64_sequoia:     "55b213b0231591e4851284c734cfec70184b44acc59a3fdeb944c3eead457864"
    sha256 cellar: :any, arm64_linux:       "a8ce40fdf861c18a6ad91504d86411a04d46cc5e62b3892eb4acfb8a7499af5d"
    sha256 cellar: :any, x86_64_linux:      "307ee2dd4a8b91b75c11fe330c08e3bcadbaee960a9b54a878182664125739af"
  end

  depends_on "cmake" => :build
  depends_on "re2c" => :build
  depends_on "hiredis"
  depends_on "llvm"
  depends_on "z3"
  depends_on "zstd"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  fails_with :clang do
    build 1500
    cause "error: reference to local binding 'src_data' declared in enclosing function 'IR::State::copyUBFromBB'"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DBUILD_LLVM_UTILS=ON", "-DBUILD_TV=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      int main(void) { return 0; }
    C

    clang = formula_opt_bin("llvm")/"clang"
    system clang, "-O3", "test.c", "-S", "-emit-llvm",
                  "-fpass-plugin=#{lib}/#{shared_library("tv")}",
                  "-Xclang", "-load",
                  "-Xclang", lib/shared_library("tv")
  end
end
