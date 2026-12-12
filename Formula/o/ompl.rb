class Ompl < Formula
  desc "Open Motion Planning Library consists of many motion planning algorithms"
  homepage "https://ompl.kavrakilab.org/"
  url "https://github.com/ompl/ompl/archive/refs/tags/2.0.3.tar.gz"
  sha256 "be51aa2c5ffaeab48be713eb90f3fa399fa2dc8f9b5fe1681cce22722cd64ea4"
  license "BSD-3-Clause"
  revision 1
  head "https://github.com/ompl/ompl.git", branch: "main"

  # We check the first-party download page because the "latest" GitHub release
  # isn't a reliable indicator of the latest version on this repository.
  livecheck do
    url "https://ompl.kavrakilab.org/download.html"
    regex(/href=.*?ompl[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "a0113cb50ebf32f2855248d1097661dab1abb0639e208f494dd04a5d236e99ea"
    sha256 cellar: :any, arm64_golden_gate: "fc71a6dc01dfd24196a49cf0d7f03845b6ed20da58f23ee2b7762e686ac9d8e7"
    sha256 cellar: :any, arm64_tahoe:       "b1581a1040d84e7148917f3279baef09fdf6bac6ee8982df8bbe7f695c8c6e9e"
    sha256 cellar: :any, arm64_sequoia:     "356b5fe35cd1b75a7c2ed35546cc56f0da27c611c6b0d1655adb38044177b9b1"
    sha256 cellar: :any, arm64_linux:       "15fd95b67d073a386570e03b5e0803efcd0a49ad47f1eb2c02ace4715a66c464"
    sha256 cellar: :any, x86_64_linux:      "59657b7691b3b994cbe149b0a86f17566ab83b12264a41c801d7d59f32c3743c"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "boost"
  depends_on "eigen"
  depends_on "flann"
  depends_on "ode"

  deny_network_access!

  def install
    args = %w[
      -DOMPL_REGISTRATION=OFF
      -DOMPL_BUILD_DEMOS=OFF
      -DOMPL_BUILD_TESTS=OFF
      -DOMPL_BUILD_PYBINDINGS=OFF
      -DOMPL_BUILD_PYTESTS=OFF
      -DCMAKE_DISABLE_FIND_PACKAGE_spot=ON
      -DCMAKE_DISABLE_FIND_PACKAGE_Triangle=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <ompl/base/spaces/RealVectorBounds.h>
      #include <cassert>
      int main(int argc, char *argv[]) {
        ompl::base::RealVectorBounds bounds(3);
        bounds.setLow(0);
        bounds.setHigh(5);
        assert(bounds.getVolume() == 5 * 5 * 5);
      }
    CPP

    system ENV.cxx, "test.cpp", "-I#{include}/ompl-#{version.major_minor}", "-L#{lib}", "-lompl", "-o", "test"
    system "./test"
  end
end
