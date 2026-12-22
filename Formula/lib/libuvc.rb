class Libuvc < Formula
  desc "Cross-platform library for USB video devices"
  homepage "https://libuvc.github.io/"
  url "https://github.com/libuvc/libuvc/archive/refs/tags/v0.0.10.tar.gz"
  sha256 "a6ca56ce8688be5d593951476faf2e11a4e07d260ebd59596e7fd561ed8d7345"
  license "BSD-3-Clause"
  head "https://github.com/libuvc/libuvc.git", branch: "master"

  bottle do
    manifest_sha256 "b6bf12684b20aeb076be01187813446dfc0242f4cc132f7245c9e8223932ba77"
    sha256 cellar: :any, arm64_golden_gate: "ee156e54959dc9918abcb0a967e43882c97f202dcb337db06ee23134bb3f1d38"
    sha256 cellar: :any, arm64_tahoe:       "004707b86d050a2251b35cd493328d990bef9d215ccbfb5cca94bb52b02fa1dc"
    sha256 cellar: :any, arm64_sequoia:     "c67f5fba6633280d988d662d9a3defe581fe9fbc1206e1126b84593bbc83e333"
    sha256 cellar: :any, arm64_linux:       "af30a1d670eaa5c446d9b3a95433c2f138509057188fec5fa4be3c2767281fda"
    sha256 cellar: :any, x86_64_linux:      "25659624bd0e470bd79be4d1c0eb22a4d2fbeba71548f80d664486df94353ec7"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => [:build, :test]
  depends_on "libusb"

  deny_network_access!

  def install
    # Workaround to build with CMake 4
    args = %w[-DCMAKE_POLICY_VERSION_MINIMUM=3.5]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <libuvc/libuvc.h>
      int main() {
        uvc_context_t *ctx;
        uvc_error_t res = uvc_init(&ctx, NULL);
        if (res != UVC_SUCCESS) return 1;
        uvc_exit(ctx);
        return 0;
      }
    C

    flags = shell_output("pkgconf --cflags --libs libuvc").strip.split
    system ENV.cc, "test.c", "-o", "test", *flags
    system "./test"
  end
end
