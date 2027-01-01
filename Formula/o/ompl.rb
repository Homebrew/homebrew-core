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
    manifest_sha256 "1ad34f81a9babbf0471a884a6aee159865f82f1c9ba0b78f34dacf12045399f6"
    sha256 cellar: :any, arm64_golden_gate: "9236fcc18d895b29b8dc04c8829d01727e966f9c4973f120ee3e8968de536a82"
    sha256 cellar: :any, arm64_tahoe:       "b4186bebd6c1c55ee5291a72801315367ffc04458d8f78dfade5c2b742de4218"
    sha256 cellar: :any, arm64_sequoia:     "6e5f995030cdce74c2bcad516f02898ff02881bb706c34ce32026c34d9c16f4f"
    sha256 cellar: :any, arm64_linux:       "044e09cca3755a4680b302ff14370d57b2be857b012df4985b426e3729cd4763"
    sha256 cellar: :any, x86_64_linux:      "12d05033edaee85a4d9b22436c97fc480a1fad3b6094e83373675a790d397e78"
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
