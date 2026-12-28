class Alive2 < Formula
  desc "Automatic verification of LLVM optimizations"
  homepage "https://github.com/AliveToolkit/alive2"
  url "https://github.com/AliveToolkit/alive2.git",
      tag:      "v23.0",
      revision: "a68009c9e81575bdcc249d3cc534514a76112221"
  license "MIT"
  head "https://github.com/AliveToolkit/alive2.git", branch: "master"

  bottle do
    manifest_sha256 "841932c41fe8a2b200ae314a5681be8bd198a023f1ff17c9106f4ad57a181dc3"
    sha256 cellar: :any, arm64_golden_gate: "06f9d69f98930c3bf0d2bb9d5c3ea3adbda0b7e66aa9de44ecdda7e3db0f6ef7"
    sha256 cellar: :any, arm64_tahoe:       "81ec8a38475c2de7b2403ee0c57e804efd8109c77dcf9f55a94a1ff9747e563f"
    sha256 cellar: :any, arm64_sequoia:     "9660f9abb3a09268cbc957a0d2c4f0c22cee8b920fc0a00633ab3d285f020761"
    sha256 cellar: :any, arm64_linux:       "fc435d817d80bda343a3a0fb8d37aa66e20c190fc5d851accf4247063b765da8"
    sha256 cellar: :any, x86_64_linux:      "54420aafcd96fac0ab17e0b43bef456fba8fc1efe0a0a751509b5ac0af562a06"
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
