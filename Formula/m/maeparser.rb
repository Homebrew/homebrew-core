class Maeparser < Formula
  desc "Maestro file parser"
  homepage "https://github.com/schrodinger/maeparser"
  url "https://github.com/schrodinger/maeparser/archive/refs/tags/v1.3.3.tar.gz"
  sha256 "78e7571a779ea4952e752ecef57c62fb26463947e29ef7f4b31b11988d88ca07"
  license "MIT"
  revision 4
  compatibility_version 1
  head "https://github.com/schrodinger/maeparser.git", branch: "master"

  bottle do
    manifest_sha256 "4f98bf7ae19370e2012c5ffedc8117d600ac6e56d0bd286ee3359e22f8eb9e11"
    sha256 cellar: :any, arm64_golden_gate: "760b060a7252219bc1cdc6f4a2c944c191b9fbdda8df783747940c84c083dbc3"
    sha256 cellar: :any, arm64_tahoe:       "1212e98f74af4a14e9495fbbb69f60f5ea83cc5c77599ab73dd93242c4748b7c"
    sha256 cellar: :any, arm64_sequoia:     "9902db9b576b1f941c29ee5d9153e78d0de9bfb6d65969ca66415ef33bb74076"
    sha256 cellar: :any, arm64_linux:       "4c22d22c6bd952de15234d3976a2666ff5be3935fd7ba8d9e07a3dec534cda4e"
    sha256 cellar: :any, x86_64_linux:      "c8feaefa93a2dceffbe6365741a9831db5a1ae9a2a97e4904a0ff03bb996beed"
  end

  depends_on "cmake" => :build
  depends_on "boost"

  deny_network_access!

  def install
    args = ["-DMAEPARSER_BUILD_TESTS=OFF"]
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac? # Reduce overlinking to xz and zstd

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "test/MainTestSuite.cpp", "test/UsageDemo.cpp", "test/test2.maegz"
  end

  test do
    cp pkgshare.children, testpath
    system ENV.cxx, "-std=c++11", "MainTestSuite.cpp", "UsageDemo.cpp", "-o", "test",
                    "-DTEST_SAMPLES_PATH=\"#{testpath}\"", "-DBOOST_ALL_DYN_LINK",
                    "-I#{include}/maeparser", "-L#{lib}", "-lmaeparser",
                    "-L#{formula_opt_lib("boost")}", "-lboost_filesystem", "-lboost_unit_test_framework"
    system "./test"
  end
end
