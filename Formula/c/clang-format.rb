class ClangFormat < Formula
  desc "Formatting tools for C, C++, Obj-C, Java, JavaScript, TypeScript"
  homepage "https://clang.llvm.org/docs/ClangFormat.html"
  url "https://github.com/llvm/llvm-project/releases/download/llvmorg-23.1.8/llvm-project-23.1.8.src.tar.xz"
  sha256 "3c29e3e3f31b01df916fabbbf3590bb1901e6e88f96daa1891f9722a33916433"
  # The LLVM Project is under the Apache License v2.0 with LLVM Exceptions
  license "Apache-2.0" => { with: "LLVM-exception" }
  version_scheme 1
  head "https://github.com/llvm/llvm-project.git", branch: "main"

  livecheck do
    url :stable
    regex(/llvmorg[._-]v?(\d+(?:\.\d+)+)/i)
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "89dfc5b434693335216d9b1e1834f5fe9bb87f064f87ed9b2866710cd230db3d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "653207b4c81b754e41f4960b86f7bf9e7fb57e2b00f8393a3264d5c4b007bae5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a208e4eb10b8893546d93bd3521616c4e10f333062e3f3a3043cf09a7806bdc1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8917098a9da3ff92e857334b58bb684b3abff94c0c75a58a9588d255b9d70e2f"
    sha256 cellar: :any,                 arm64_linux:       "734723b4265a8cfe2ce8b35fb9722bfed3508ae86c4d0f73ddcda7802ddf663b"
    sha256 cellar: :any,                 x86_64_linux:      "06d3408ad68e28a64de9395b198c72358c4bc15db087fa1229439110d67d24f6"
  end

  depends_on "cmake" => :build

  uses_from_macos "python"

  on_linux do
    keg_only "it conflicts with llvm"
  end

  deny_network_access!

  def install
    system "cmake", "-S", "llvm", "-B", "build",
                    "-DLLVM_ENABLE_PROJECTS=clang",
                    "-DLLVM_INCLUDE_BENCHMARKS=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build", "--target", "clang-format"
    system "cmake", "--install", "build", "--component", "clang-format"
  end

  test do
    system "git", "init"
    system "git", "commit", "--allow-empty", "-m", "initial commit", "--quiet"

    # NB: below C code is messily formatted on purpose.
    (testpath/"test.c").write <<~C
      int         main(char *args) { \n   \t printf("hello"); }
    C
    system "git", "add", "test.c"

    assert_equal <<~C, shell_output("#{bin}/clang-format -style=Google test.c")
      int main(char* args) { printf("hello"); }
    C

    ENV.prepend_path "PATH", bin
    assert_match "test.c", shell_output("git clang-format", 1)
  end
end
