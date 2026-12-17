class Cminpack < Formula
  desc "Solves nonlinear equations and nonlinear least squares problems"
  homepage "http://devernay.free.fr/hacks/cminpack/cminpack.html"
  url "https://github.com/devernay/cminpack/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "7cbe2c2e7b0be439e497a27ed73e06d99f6a7782c1ef097f941e80d76daf7471"
  license "Minpack"
  compatibility_version 1
  head "https://github.com/devernay/cminpack.git", branch: "master"

  bottle do
    manifest_sha256 "81d54db2d9ef09ed58c718f82d00b641d2538c4023c17a991d8148f4ea3560fa"
    sha256 cellar: :any, arm64_golden_gate: "12425ee0ecf1be12bf4592089647ddeade35e135c191cf056db715f1815d7c52"
    sha256 cellar: :any, arm64_tahoe:       "e804c042279a8f7e8ba55b2af69b3fb4cbd2124b27c7ed70a7fe96c147a5ef15"
    sha256 cellar: :any, arm64_sequoia:     "7e9fa1f009d7b20d19fde76e5660962b95706c3f533fbad9691842d156e0844d"
    sha256 cellar: :any, arm64_linux:       "0478e3a14c921cca54fde0ecdb0911e7a8f100426f2077fd9e3ba65b52fb7323"
    sha256 cellar: :any, x86_64_linux:      "252177e59cc311960a18ea9e72028857a72fa74124b09e56ab55548ec44d21aa"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %w[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON
      -DCMINPACK_LIB_INSTALL_DIR=lib
      -DBUILD_EXAMPLES=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    man3.install Dir["docs/*.3"]
    doc.install Dir["docs/*"]
  end

  test do
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <cminpack.h>

      int main() {
          int m = 2;
          int n = 2;
          double x[2] = {-1.2, 1.0};
          double fvec[2] = {0};
          double fjac[4] = {0};
          double tol = 1e-8;
          int info = -1;
          int ipvt[2] = {0};
          int ldfjac = 2;
          int lwa = m * n + 5 * n + m;
          double wa[lwa];

          for (int i = 0; i < lwa; i++) {
              wa[i] = 0;
          }

          info = lmder1(NULL, NULL, 0, n, x, fvec, fjac, ldfjac, tol, ipvt, wa, lwa);

          if (info >= 0) {
              printf("Success: lmder1 returned %d\\n", info);
          } else {
              printf("Error: lmder1 returned %d\\n", info);
          }

          return info;
      }
    C

    system ENV.cc, "test.c", "-I#{include}/cminpack-1",
                   "-L#{lib}", "-lcminpack", "-lm", "-o", "test"
    system "./test"
  end
end
