class OpenclHeaders < Formula
  desc "C language header files for the OpenCL API"
  homepage "https://www.khronos.org/registry/OpenCL/"
  url "https://github.com/KhronosGroup/OpenCL-Headers/archive/refs/tags/v2026.12.21.tar.gz"
  sha256 "b9772a73e67dec655af06ba7f19c6b34f6f6b67f379728b5a44cf07e39eb2184"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/KhronosGroup/OpenCL-Headers.git", branch: "main"

  bottle do
    manifest_sha256 "f43d0ad1185d8eeb8f3c5c9861b39a602593ac60189474f0860921f2b550266d"
    sha256 cellar: :any_skip_relocation, all: "13bad4cc3331f6a025ae0f7669a16c69ad58cf0f9bf7553b89052859a6b3d727"
  end

  keg_only :shadowed_by_macos, "macOS provides OpenCL.framework"

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Build an `:all` bottle by adding symlinks same as macOS
    include.install_symlink "CL" => "OpenCL" if OS.linux?
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <CL/opencl.h>

      int main(void) {
        printf("opencl.h standalone test PASSED.");
        return 0;
      }
    C

    system ENV.cc, "test.c", "-o", "test", "-I#{include}"
    assert_equal "opencl.h standalone test PASSED.", shell_output("./test")
  end
end
