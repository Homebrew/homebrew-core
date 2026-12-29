class Metview < Formula
  desc "Meteorological workstation software"
  homepage "https://metview.readthedocs.io/en/latest/"
  url "https://confluence.ecmwf.int/download/attachments/3964985/Metview-5.27.0-Source.tar.gz"
  sha256 "075a8c420c4850bd6695637470ef4a4638486a82d77092c65cc7921a30cdd5f0"
  license "Apache-2.0"
  revision 1

  livecheck do
    url "https://confluence.ecmwf.int/display/METV/Releases"
    regex(/href=.*?Metview[._-]v?(\d+(?:\.\d+)+)-Source\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "b18030668f3d6105085f95ed8d6b6b665425ee9e4115dfdcbf68e382f4730b27"
    sha256 cellar: :any, arm64_golden_gate: "b8373a55eaa5fe6f603b5af8fca4237aa9e4d3c481a7a0fc51594990092a3edb"
    sha256 cellar: :any, arm64_tahoe:       "41745e808f0f20ad717d2ade8986687a9fdeced83692afdfe4275068c35b0566"
    sha256 cellar: :any, arm64_sequoia:     "3dc777b37a5dd81209e5d28c5dd14870ff4bb21abf138cd01474fa704f854941"
    sha256 cellar: :any, arm64_linux:       "bd2a50abfa8d0942abfdfc64594634378ea23e9d80d643dfb9a0b859703c5caf"
    sha256 cellar: :any, x86_64_linux:      "7703a7e3148f1bad9dee0bc5ed2e1fc8c88ea072192cedcb7b670cd87df6a4ac"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "eccodes"
  depends_on "eigen" => :no_linkage
  depends_on "fftw"
  depends_on "gcc" # for gfortran
  depends_on "gdbm"
  depends_on "libaec"
  depends_on "lz4"
  depends_on "magics"
  depends_on "netcdf"
  depends_on "netcdf-cxx"
  depends_on "openblas"
  depends_on "pango"
  depends_on "qt5compat"
  depends_on "qtbase"
  depends_on "qtsvg"
  depends_on "snappy"

  uses_from_macos "bison" => :build
  uses_from_macos "flex"  => :build
  uses_from_macos "bzip2"
  uses_from_macos "curl"

  on_macos do
    depends_on "libomp"
  end

  on_linux do
    depends_on "libtirpc"
    depends_on "libuuid"
  end

  allow_network_access! :test

  def install
    args = %W[
      -DENABLE_MIR_DOWNLOAD_MASKS=OFF
      -DENABLE_BUILD_TOOLS=OFF
      -DENABLE_ECKIT_CMD=OFF
      -DENABLE_TESTS=OFF
      -DFFTW_PATH=#{formula_opt_prefix("fftw")}
    ]

    if OS.linux?
      args += %W[
        -DENABLE_CLANG_TIDY=OFF
        -DRPC_PATH=#{formula_opt_prefix("libtirpc")}
        -DRPC_INCLUDE_DIR=#{formula_opt_include("libtirpc")}/tirpc
      ]
    else
      args << "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs"
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Avoid references to Homebrew shims directory
    # (ecbuild stores some references to the build directory - not used, so we can remove them)
    rm lib/"metview-bundle/bin/metview_bin/compile"
    rm_r lib/"metview-bundle/lib/pkgconfig"
    rm_r lib/"metview-bundle/include"
  end

  test do
    # test that the built-in programming language can print a string
    (testpath/"test_binary_run_hello.mv").write <<~EOS
      print("Hello world")
    EOS
    binary_output = shell_output("#{bin}/metview -nocreatehome -b test_binary_run_hello.mv")
    assert_match "Hello world", binary_output

    # test that the built-in programming language can compute a number
    (testpath/"test_binary_run_maths.mv").write <<~EOS
      print(6*7)
    EOS
    binary_output = shell_output("#{bin}/metview -nocreatehome -b test_binary_run_maths.mv")
    assert_match "42", binary_output

    # test that Metview is linked properly with eccodes and magics and can produce a plot from GRIB data
    (testpath/"test_binary_run_grib_plot.mv").write <<~EOS
      gpt = create_geo(latitudes:|5, 10, 15|, longitudes:|30, 40, 35|, values: |5, 1, 3|)
      grib = geo_to_grib(geopoints: gpt, grid: [5,5])
      grid_shading = mcont(
        contour_shade                  : "on",
        contour_shade_technique        : "grid_shading")
      setoutput(png_output(output_name:"test"))
      plot(grib, grid_shading)
    EOS
    system bin/"metview", "-nocreatehome", "-b", "test_binary_run_grib_plot.mv"
    assert_path_exists testpath/"test.1.png"
  end
end
