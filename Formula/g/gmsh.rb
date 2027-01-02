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
    rebuild 1
    manifest_sha256 "6f9f3c7f57b4db2e5f4162df4a3b3c558f9022325b564259838576a53c52f94d"
    sha256 cellar: :any, arm64_golden_gate: "e968111c2154480cb358cf7f62943a01bc2ad705ee97a360418e463b4f926315"
    sha256 cellar: :any, arm64_tahoe:       "629e83f4bc58f95d872f0823c6e1bcfac22d06764397ab9b9aee91eea72d3723"
    sha256 cellar: :any, arm64_sequoia:     "02a7f336990e5787915546004a68b15682a167bade39f7eb68e50c01dd27129f"
    sha256 cellar: :any, arm64_linux:       "9fc8d284066767d9a8121c011aa3480b0afca3452bfd3f2efeb3b07eb45cce24"
    sha256 cellar: :any, x86_64_linux:      "956d6098dddd0fa3f8e2f8f4ce6ddf3552567c1552b091620bf58ceee4099788"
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
    depends_on "libglvnd"
    depends_on "libx11"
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
