class Qbs < Formula
  desc "Build tool for developing projects across multiple platforms"
  homepage "https://wiki.qt.io/Qbs"
  url "https://download.qt.io/official_releases/qbs/3.4.1/qbs-src-3.4.1.tar.gz"
  sha256 "ee58dd5d51dcafdf4fa7dd7bb88b290df8603cc4ca14abba2fb67e6d088eb738"
  license all_of: [
    { any_of: ["LGPL-3.0-only", "GPL-2.0-only"] },
    { any_of: ["LGPL-3.0-only", "LGPL-2.1-only" => { with: "Qt-LGPL-exception-1.1" }] },
    { "GPL-3.0-only" => { with: "Qt-GPL-exception-1.0" } },
  ]
  head "https://code.qt.io/qbs/qbs.git", branch: "master"

  livecheck do
    url "https://download.qt.io/official_releases/qbs/"
    regex(%r{href=["']?v?(\d+(?:\.\d+)+)/?["' >]}i)
  end

  bottle do
    manifest_sha256 "b7ec55de9299eaa8611261e865a5c83c2e54bbe7a5f14fd9252f50233f9dfb8a"
    sha256 cellar: :any, arm64_golden_gate: "b31cd868f69e3d5db5603739e0d2ae65937564bfdd2eb2521d2290623a35e064"
    sha256 cellar: :any, arm64_tahoe:       "996efe8f71dfdaa42f2cd2a021cc111c96ccbffeec0016b8bb42b14d692ecc1d"
    sha256 cellar: :any, arm64_sequoia:     "20f47c8d2050d0f43839bb52f44d4f26cb0878533847faf156219aab39008bf9"
    sha256 cellar: :any, arm64_linux:       "b97cf5f62c0e486571f64335e4e701a080901a86574a0ead9c2229d992d07916"
    sha256 cellar: :any, x86_64_linux:      "7436af70d4d29312672ba9d8d4862c992aa08b7bfc511fa4a0dcedcd37aefca5"
  end

  depends_on "cmake" => :build
  depends_on "qt5compat"
  depends_on "qtbase"

  deny_network_access!

  def install
    args = %w[
      -DQBS_ENABLE_RPATH=NO
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      int main() {
        return 0;
      }
    C

    (testpath/"test.qbs").write <<~QBS
      import qbs

      CppApplication {
        name: "test"
        files: ["test.c"]
        consoleApplication: true
      }
    QBS

    system bin/"qbs", "run", "-f", "test.qbs"
  end
end
