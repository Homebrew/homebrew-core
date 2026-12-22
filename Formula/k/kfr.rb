class Kfr < Formula
  desc "Fast, modern C++ DSP framework"
  homepage "https://www.kfrlib.com/"
  url "https://github.com/kfrlib/kfr/archive/refs/tags/7.3.0.tar.gz"
  sha256 "4341bb0876816869a4d590ddcc9a21f5100510760f27c969a27fdf20a4afbd1f"
  license "GPL-2.0-or-later"

  bottle do
    manifest_sha256 "543083a9bc4829cf79aa1af56e5ffb88fe4e38e5aeaa6c84636fc52305eb8d47"
    sha256 cellar: :any,                 arm64_golden_gate: "70fa46a1f96ceb5bd46fe6f6e261ad29092ca40ef92f44be28cb6cb8327a9e85"
    sha256 cellar: :any,                 arm64_tahoe:       "1d948d9243452e815b91df0d4f3a9460446a546d6b5c6382eedf23afcf4b7467"
    sha256 cellar: :any,                 arm64_sequoia:     "02d84e3bef42d1846fa708c0ca18e50b9c899a66f0cd342652f35be7c135f0b4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "83ae13a92bbad5fe27236fc3312e5561a03222f3019f8d5daa740aee9090b618"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3a730e8e56d74d5390efae00a764107d981e89a7817f95ed53bd028d6b412777"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build

  on_arm do
    # FIXME: `uses_from_macos` is not allowed in `on_arm` block
    on_linux do
      depends_on "llvm"
    end

    fails_with :gcc do
      cause "ARM builds require Clang compiler"
    end
  end

  deny_network_access!

  def install
    args = ["-DKFR_USE_BOOST=ON"]
    # C API requires some clang extensions.
    if ENV.compiler == :clang
      args += ["-DKFR_ENABLE_CAPI_BUILD=ON", "-DCMAKE_POSITION_INDEPENDENT_CODE=ON"]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <kfr/io.hpp>

      using namespace kfr;

      int main() {
        println("Hello KFR!");
        return 0;
      }
    CPP

    ENV.clang if OS.linux? && Hardware::CPU.arm?
    system ENV.cxx, "test.cpp", "-std=c++20", "-I#{include}", "-L#{lib}", "-lkfr_io",
                    "-o", "test"
    assert_equal "Hello KFR!", shell_output("./test").chomp
  end
end
