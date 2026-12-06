class Rtrlib < Formula
  desc "C implementation of the RPKI-Router protocol client"
  homepage "https://rtrlib.realmv6.org/"
  url "https://github.com/rtrlib/rtrlib/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "8cc99343dc3ea8908cd9710ba1f72a1ddce591bf80bfd7d656dbc4568f560ada"
  license "MIT"
  compatibility_version 1
  head "https://github.com/rtrlib/rtrlib.git", branch: "master"

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libssh"

  deny_network_access!

  def install
    args = %W[
      -DRTRLIB_TRANSPORT_SSH=ON
      -DCMAKE_POLICY_VERSION_MINIMUM=3.5
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <rtrlib/rtrlib.h>

      int main(void)
      {
        struct pfx_table pfxt;

        pfx_table_init(&pfxt, NULL);
        pfx_table_free(&pfxt);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lrtr", "-o", "test"
    system "./test"
    assert_match "Usage", shell_output("#{bin}/rtrclient -h 2>&1", 1)
  end
end
