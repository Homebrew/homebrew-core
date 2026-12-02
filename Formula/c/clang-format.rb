class ClangFormat < Formula
  desc "Formatting tools for C, C++, Obj-C, Java, JavaScript, TypeScript"
  homepage "https://clang.llvm.org/docs/ClangFormat.html"
  url "https://github.com/llvm/llvm-project/releases/download/llvmorg-23.1.7/llvm-project-23.1.7.src.tar.xz"
  sha256 "dad1251bcc0b96000c6dc68097b571b7de9794cb77c30c0adbd35d297de6923c"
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
    manifest_sha256 "a5e1231562eb4573df5ec5a8aadba8e9f7e3e0d34dcc58ce4f32a0377e1f6b25"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "89613fa9e758bd544f16b2bb79b7520bf51eac5fc27c8f48e0ed3349fe89b31a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3c5c0fe4d62df71721c82443a4fadea2a68196af8d11e613fecfc8ecac2b5341"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d912b4c57817fe2f0829193b6c3d97cb9b84db804b155ca39d91b185c733f0ea"
    sha256 cellar: :any,                 arm64_linux:       "7de4d69fcaa55b09486a3ef401441f5f8827036c2e7685e2c3f17c583e5bfd60"
    sha256 cellar: :any,                 x86_64_linux:      "c5b19e73f21c5e8995c8b02ec54554d0f87aa3d0e553672557cc4903f52ba3e6"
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
