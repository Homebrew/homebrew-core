class Libomp < Formula
  desc "LLVM's OpenMP runtime library"
  homepage "https://openmp.llvm.org/"
  url "https://github.com/llvm/llvm-project/releases/download/llvmorg-23.1.7/llvm-project-23.1.7.src.tar.xz"
  sha256 "dad1251bcc0b96000c6dc68097b571b7de9794cb77c30c0adbd35d297de6923c"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^llvmorg[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b8fba3382de8e7810edc5142594651f551ac01fcd730934201e1bc859afe13d8"
    sha256 cellar: :any, arm64_golden_gate: "638c872c701a8b6f8a89dd9d4c77892798eeb8f1ca4462bd9b3755c73010db70"
    sha256 cellar: :any, arm64_tahoe:       "c1b2bd7abc8aa09696df79e65c82ef1993c2054973a88e2a34ae60e53589cd49"
    sha256 cellar: :any, arm64_sequoia:     "fb1add8ed517bc2a4af1e2e370f88dadb1fb89e453d9869bb875e9a9b2134ad5"
    sha256 cellar: :any, arm64_linux:       "e8347b42b7c49e8b77a7871fd50094786bdd97ee20ecd190988cd6310a238a40"
    sha256 cellar: :any, x86_64_linux:      "2d85fc054864b31648011e44d3c5b057a0e4b7ab818138ea490727345324c8b6"
  end

  # Ref: https://github.com/Homebrew/homebrew-core/issues/112107
  keg_only "it can override GCC headers and result in broken builds"

  depends_on "cmake" => :build
  uses_from_macos "llvm" => :build

  on_linux do
    depends_on "python@3.15"
  end

  deny_network_access!

  def install
    # Disable LIBOMP_INSTALL_ALIASES, otherwise the library is installed as
    # libgomp alias which can conflict with GCC's libgomp.
    args = %w[
      -DLIBOMP_INSTALL_ALIASES=OFF
      -DLLVM_ENABLE_RUNTIMES=openmp
      -DOPENMP_ENABLE_OMPT_TOOLS=OFF
    ]
    args << "-DOPENMP_ENABLE_LIBOMPTARGET=OFF" if OS.linux?

    system "cmake", "-S", "runtimes", "-B", "build/shared", *args, *std_cmake_args
    system "cmake", "--build", "build/shared"
    system "cmake", "--install", "build/shared"

    system "cmake", "-S", "runtimes", "-B", "build/static",
                    "-DLIBOMP_ENABLE_SHARED=OFF",
                    *args, *std_cmake_args
    system "cmake", "--build", "build/static"
    system "cmake", "--install", "build/static"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <omp.h>
      #include <array>
      int main (int argc, char** argv) {
        std::array<size_t,2> arr = {0,0};
        #pragma omp parallel num_threads(2)
        {
            size_t tid = omp_get_thread_num();
            arr.at(tid) = tid + 1;
        }
        if(arr.at(0) == 1 && arr.at(1) == 2)
            return 0;
        else
            return 1;
      }
    CPP
    system ENV.cxx, "-Werror", "-Xpreprocessor", "-fopenmp", "test.cpp", "-std=c++11",
                    "-I#{include}", "-L#{lib}", "-lomp", "-o", "test"
    system "./test"
  end
end
