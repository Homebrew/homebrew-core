class Primecount < Formula
  desc "Fast prime counting function program and C/C++ library"
  homepage "https://github.com/kimwalisch/primecount"
  url "https://github.com/kimwalisch/primecount/archive/refs/tags/v9.1.tar.gz"
  sha256 "3f0935f74933acaab2ca06e58f8af6cff2e7dc3cc221db0ff5ad6ad9c83f64b1"
  license "BSD-2-Clause"
  revision 1

  bottle do
    manifest_sha256 "83eaf6f20e5edcb6f1747d3e52d7a19475a5a084337ff7935bd1e3461165e77e"
    sha256 cellar: :any, arm64_golden_gate: "bc4ddf3498c9c4a39d93ac0d3ce9cb99dca2a9946e6cb36f3419d72b2eb1becb"
    sha256 cellar: :any, arm64_tahoe:       "a2341fd02cee22c4e5459bb50aceba0f305670c1fb696cdf2102cad583f82455"
    sha256 cellar: :any, arm64_sequoia:     "9744f2b491cb5c9eeb74cf26f09e284878ccb84212564d9314526215e747cab0"
    sha256 cellar: :any, arm64_linux:       "ba46a23c9cc7afe9bc9087fde1aba0035233918a44d8ec056da21511c038c284"
    sha256 cellar: :any, x86_64_linux:      "59127d0c3a55faf56b33db8ff3b1ba8b16e492f07159454da97d301a34783e00"
  end

  depends_on "cmake" => :build
  depends_on "primesieve"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DBUILD_SHARED_LIBS=ON",
                                              "-DBUILD_LIBPRIMESIEVE=OFF",
                                              "-DCMAKE_INSTALL_RPATH=#{rpath}",
                                              *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_equal "37607912018\n", shell_output("#{bin}/primecount 1e12")
  end
end
