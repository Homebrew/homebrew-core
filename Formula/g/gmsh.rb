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
    manifest_sha256 "27b5cb0dc1f1edf973a701b29d7009d91ef972ba75ed1fd449fa563571293c5d"
    sha256 cellar: :any, arm64_golden_gate: "4afef6d6cf68a3193c34fdf5221c3db3a092d3b7ac88a4465bcac7edfef5aef6"
    sha256 cellar: :any, arm64_tahoe:       "b00bf97a50c1922999164c664cd01f64b0ef4df04fbbc92f759f7e3d9be28fc0"
    sha256 cellar: :any, arm64_sequoia:     "0495a9d62bd9deef7610c7b148842f74470cfe3cb1a84630fae43a0d6824c486"
    sha256 cellar: :any, arm64_linux:       "c0a4692baf571fae5ced7e14df55dd701763154f0847bad5416363355b6b6e36"
    sha256 cellar: :any, x86_64_linux:      "94c184b91063f6e143acefddb6b4ca0abf518f13ee4c528a2ae27a181ff29861"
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
