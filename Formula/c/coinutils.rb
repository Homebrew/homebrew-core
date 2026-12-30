class Coinutils < Formula
  desc "COIN-OR utilities"
  homepage "https://github.com/coin-or/CoinUtils"
  url "https://github.com/coin-or/CoinUtils/archive/refs/tags/releases/2.11.14.tar.gz"
  sha256 "251daad730afaeadba20d6a4abca7cd162ae88b06f70d6b877ebb67a1bca95c6"
  license "EPL-2.0"
  compatibility_version 1
  head "https://github.com/coin-or/CoinUtils.git", branch: "master"

  livecheck do
    url :homepage
    regex(%r{^(?:releases/)?(\d+(?:\.\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "daee72861dd2a2507721976e2d1fc1df72f39a9bb952dfb5a628dc3f958fa463"
    sha256 cellar: :any, arm64_golden_gate: "7b4a08394fca0678d97256b3fe68b00af7a8b92d0041dea9fe3ec0bb095c764f"
    sha256 cellar: :any, arm64_tahoe:       "de1ea6c353f8e23c3619af818bb134626230bda4c011bd7e2c666001058b19fd"
    sha256 cellar: :any, arm64_sequoia:     "a3eaa2a5ec1ae3cc0bf09515f87fc9d624968e2c3ec1698104e765014b8a677e"
    sha256 cellar: :any, arm64_linux:       "f3eec3b362f96351ba530e64c78729f97f641f14c06f438b2eac3ebfa6562cfe"
    sha256 cellar: :any, x86_64_linux:      "73e516358df14152e1cbc39707eac8e42fc488e70d9fab463dd044b7e1ac8834"
  end

  depends_on "pkgconf" => :build
  depends_on "openblas"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  resource "homebrew-coin-or-tools-data-sample-p0201-mps", :test do
    url "https://raw.githubusercontent.com/coin-or-tools/Data-Sample/releases/1.2.11/p0201.mps"
    sha256 "8352d7f121289185f443fdc67080fa9de01e5b9bf11b0bf41087fba4277c07a4"
  end

  deny_network_access!

  def install
    args = [
      "--datadir=#{pkgshare}",
      "--includedir=#{include}/coinutils",
      "--with-blas-incdir=#{formula_opt_include("openblas")}",
      "--with-blas-lib=-L#{formula_opt_lib("openblas")} -lopenblas",
      "--with-lapack-incdir=#{formula_opt_include("openblas")}",
      "--with-lapack-lib=-L#{formula_opt_lib("openblas")} -lopenblas",
    ]

    system "./configure", *args, *std_configure_args
    system "make"
    # Deparallelize due to error 1: "mkdir: #{include}/coinutils/coin: File exists."
    # https://github.com/coin-or/Clp/issues/109
    ENV.deparallelize { system "make", "install" }
  end

  test do
    testpath.install resource("homebrew-coin-or-tools-data-sample-p0201-mps")

    (testpath/"test.cpp").write <<~CPP
      #include <CoinMpsIO.hpp>
      int main() {
        CoinMpsIO mpsIO;
        return mpsIO.readMps("#{testpath}/p0201.mps");
      }
    CPP

    system ENV.cxx, "test.cpp", "-I#{opt_include}/coinutils/coin",
      "-L#{opt_lib}", "-lCoinUtils"
    system "./a.out"
  end
end
