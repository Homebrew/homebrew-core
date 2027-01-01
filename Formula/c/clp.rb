class Clp < Formula
  desc "Linear programming solver"
  homepage "https://github.com/coin-or/Clp"
  url "https://github.com/coin-or/Clp/archive/refs/tags/releases/1.17.12.tar.gz"
  sha256 "a518e72619d547ec201939605abf07a6161fcb8b942c9420475d097f32fe90e7"
  license "EPL-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(%r{^(?:releases/)?v?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "4678bf9b2cd0b35da6f6d8470d78666dee75152b23e50c5110f1b6a476186141"
    sha256 cellar: :any, arm64_golden_gate: "e9f537b8e95a837b83c550f34a3b8529af2de201df53729b7614b4a669b986ea"
    sha256 cellar: :any, arm64_tahoe:       "14536c0a5e0b9d0e6d9f92c01b230eb1e540fa3d5a7f5e6001092b1595f87be8"
    sha256 cellar: :any, arm64_sequoia:     "9f05cac820ac5a26b5dd918f57532cd05e6eff25d884b43b4240ecc6349e5303"
    sha256 cellar: :any, arm64_linux:       "f6a65389a379c77854e50d52c023308eae4fa5d8e67d9124bd8babc3f9520e51"
    sha256 cellar: :any, x86_64_linux:      "eb07dee54d75c3ae7b6b58b07350f5ec2413841faf75a887622b9207f0188217"
  end

  depends_on "pkgconf" => [:build, :test]
  depends_on "coinutils"
  depends_on "openblas"
  depends_on "osi"

  resource "coin-or-tools-data-sample-p0033-mps", :test do
    url "https://raw.githubusercontent.com/coin-or-tools/Data-Sample/releases/1.2.13/p0033.mps"
    sha256 "8ccff819023237c79ef32e238a5da9348725ce9a4425d48888baf3a0b3b42628"
  end

  deny_network_access!

  def install
    # Work around https://github.com/coin-or/Clp/issues/109:
    # Error 1: "mkdir: #{include}/clp/coin: File exists."
    mkdir include/"clp/coin"

    args = [
      "--datadir=#{pkgshare}",
      "--disable-silent-rules",
      "--includedir=#{include}/clp",
      "--with-blas-incdir=#{formula_opt_include("openblas")}",
      "--with-blas-lib=-L#{formula_opt_lib("openblas")} -lopenblas",
      "--with-lapack-incdir=#{formula_opt_include("openblas")}",
      "--with-lapack-lib=-L#{formula_opt_lib("openblas")} -lopenblas",
    ]
    system "./configure", *args, *std_configure_args
    system "make", "install"
  end

  test do
    resource("coin-or-tools-data-sample-p0033-mps").stage testpath
    system bin/"clp", "-import", testpath/"p0033.mps", "-primals"
    (testpath/"test.cpp").write <<~CPP
      #include <ClpSimplex.hpp>
      int main() {
        ClpSimplex model;
        int status = model.readMps("#{testpath}/p0033.mps", true);
        if (status != 0) { return status; }
        status = model.primal();
        return status;
      }
    CPP
    pkg_config_flags = shell_output("pkg-config --cflags --libs clp").chomp.split
    system ENV.cxx, "test.cpp", *pkg_config_flags
    system "./a.out"
  end
end
