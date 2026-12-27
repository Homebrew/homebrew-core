class Soplex < Formula
  desc "Optimization package for solving linear programming problems (LPs)"
  homepage "https://soplex.zib.de/", browsed: "2026-09-18"
  url "https://soplex.zib.de/download/release/soplex-8.1.1.tgz"
  sha256 "22312b76bb076cd4371fe1f788514e14590c8d2627fc218fb904263245091e58"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url "https://soplex.zib.de/soplexdata.js"
    regex(/["']name["']:\s*?["']soplex[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "441228cb72b96cbfbf1caa8399ebedc8e9af5feaa3556b4bcd12aa21a2f8bc8d"
    sha256 cellar: :any, arm64_golden_gate: "e172fa76e5f0c6034f246b280de22731ac6a45604f44ccc0ce53c69f657c2532"
    sha256 cellar: :any, arm64_tahoe:       "77c8c3f71771b671c0bcdf9e9ba97002b652c05462b0aab95e96d3bfe449f353"
    sha256 cellar: :any, arm64_sequoia:     "8303baa01e0974374455ea9fd50c6982c47ec862335434cdc35e261b0a8711e6"
    sha256 cellar: :any, arm64_linux:       "6406cd79d0ffb480e3554b9dc085efeb9a8668f9404cbcaa8a550233b3b0d9ba"
    sha256 cellar: :any, x86_64_linux:      "78457792a6fd98bde26158ae46437d5f9c93106244989ab185cd2e0a45de84fb"
  end

  depends_on "cmake" => :build
  depends_on "boost" => :no_linkage
  depends_on "gmp"
  depends_on "mpfr"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DPAPILO=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "src/example.cpp"
  end

  test do
    (testpath/"test.lp").write <<~EOS
      Maximize
       obj: x1 + 2 x2 + 3 x3 + x4
      Subject To
       c1: - x1 + x2 + x3 + 10 x4 <= 20
       c2: x1 - 3 x2 + x3 <= 30
       c3: x2 - 3.5 x4 = 0
      Bounds
       0 <= x1 <= 40
       2 <= x4 <= 3
      General
       x4
      End
    EOS
    assert_match "problem is solved [optimal]",
      shell_output("#{bin}/soplex test.lp")
    assert_match "problem is solved [optimal]",
      shell_output("#{bin}/soplex test.lp -f0 -o0 --readmode=1 --solvemode=2")

    system ENV.cxx, pkgshare/"example.cpp", "-std=c++14", "-L#{lib}", "-I#{include}",
      "-L#{formula_opt_lib("gmp")}", "-L#{formula_opt_lib("mpfr")}",
      "-lsoplex", "-lz", "-lgmp", "-lmpfr", "-o", "test"
    system "./test"
  end
end
