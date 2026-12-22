class Gmsh < Formula
  desc "3D finite element grid generator with CAD engine"
  homepage "https://gmsh.info/"
  url "https://gmsh.info/src/gmsh-5.0.0-source.tgz"
  sha256 "53c52947240ef56edd82ca568f82345a0b4b7814e6090bb473233dab32b56851"
  license "GPL-2.0-or-later"
  revision 1
  head "https://gitlab.onelab.info/gmsh/gmsh.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?gmsh[._-]v?(\d+(?:\.\d+)+)[._-]source\.t/i)
  end

  bottle do
    manifest_sha256 "47b762304231385ae81efd2013b6e2a2cd33fa57b4feec93486519b228bde6b3"
    sha256 cellar: :any, arm64_golden_gate: "78e376d7d946a40d0e6bc0f296cbccffc98c6265f3fb41b701d452d00cfe2d62"
    sha256 cellar: :any, arm64_tahoe:       "4eaad1d2f2b0ecb33842248879d85f502dcfae7e1e1cf2de61e9661e192cf655"
    sha256 cellar: :any, arm64_sequoia:     "14aa85717a8d0e8e7fbf5eed79fdd904478ba604c49a5d3e9e64c6c0cf64b5de"
    sha256 cellar: :any, arm64_linux:       "dd2418463bf81ab98d438a1e8a3404b470c04ae97dc652b503dcf36f17afb28e"
    sha256 cellar: :any, x86_64_linux:      "feaa55f37b3c6b71957e1f436f130098149757fb18664e0ef98b1863f02238d5"
  end

  depends_on "cmake" => :build
  depends_on "eigen" => :build
  depends_on "cairo"
  depends_on "fltk"
  depends_on "gmp"
  depends_on "jpeg-turbo"
  depends_on "libpng"
  depends_on "metis"
  depends_on "opencascade"

  on_macos do
    depends_on "freetype"
    depends_on "libomp"
  end

  on_linux do
    depends_on "libx11"
    depends_on "mesa"
    depends_on "mesa-glu"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Remove some bundled libraries to make sure brew formula is used,
    # keeping the license files that `cmake --install` copies
    rm_r(Dir["contrib/{eigen,metis}/*"] - Dir["contrib/eigen/COPYING.*"] - ["contrib/metis/LICENSE.txt"])

    # Fix compile with newer Clang
    ENV.append_to_cflags "-Wno-implicit-function-declaration" if DevelopmentTools.clang_build_version >= 1403

    ENV["CASROOT"] = formula_opt_prefix("opencascade")

    args = %w[
      -DENABLE_OS_SPECIFIC_INSTALL=OFF
      -DENABLE_BUILD_LIB=ON
      -DENABLE_BUILD_SHARED=ON
      -DENABLE_PETSC=OFF
      -DENABLE_SLEPC=OFF
      -DENABLE_OCC=ON
      -DENABLE_CGNS=OFF
      -DENABLE_SYSTEM_CONTRIB=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Move onelab.py into libexec instead of bin
    libexec.install bin/"onelab.py"
  end

  test do
    system bin/"gmsh", share/"doc/gmsh/examples/simple_geo/tower.geo", "-parse_and_exit"
  end
end
