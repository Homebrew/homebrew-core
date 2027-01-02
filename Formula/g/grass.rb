class Grass < Formula
  include Language::Python::Shebang

  desc "Computational engine for raster, vector, and geospatial processing"
  homepage "https://grass.osgeo.org/"
  url "https://github.com/OSGeo/grass/releases/download/8.6.0/grass-8.6.0.tar.gz"
  sha256 "4af32c3542446282b2f8ba3b52b5822bd3ed9a0936d4b869afa57e44f0cee2dd"
  license "GPL-2.0-or-later"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  depends_on "gettext" => :build
  depends_on "pkgconf" => :build
  depends_on "python-setuptools" => :build
  depends_on "zensical" => :build

  depends_on "cairo"
  depends_on "cmake" => :no_linkage # g.extension runs it to build addons
  depends_on "fftw"
  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "gdal"
  depends_on "geos"
  depends_on "libpng"
  depends_on "libpq"
  depends_on "libsvm"
  depends_on "libtiff"
  depends_on "netcdf"
  depends_on "numpy" => :no_linkage
  depends_on "openblas"
  depends_on "openssl@4"
  depends_on "pdal"
  depends_on "pillow" => :no_linkage
  depends_on "proj"
  depends_on "python-matplotlib" => :no_linkage
  depends_on "python@3.15"
  depends_on "readline"
  depends_on "sqlite" # needs sqlite3_enable_load_extension
  depends_on "unixodbc"
  depends_on "wxpython" => :no_linkage
  depends_on "zstd"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "bzip2"

  on_macos do
    depends_on "gettext"
    depends_on "libomp"
  end

  on_linux do
    depends_on "libglvnd"
    depends_on "libx11"
    depends_on "mesa" => :no_linkage
    depends_on "mesa-glu"
    depends_on "zlib-ng-compat"
  end

  pypi_packages package_name:   "",
                extra_packages: %w[python-dateutil termcolor tzdata]

  resource "psycopg2" do
    url "https://files.pythonhosted.org/packages/91/81/6ea19b8b28feb9405c8c87a307776614d6e404bdb98467d1ce10a39d2c1d/psycopg2-2.9.13.tar.gz"
    sha256 "d36784fc2dae69523ba4b79c7d1d1b4d6e83e87836874f111262f4db940b16a6"

    livecheck do
      url :url
      strategy :pypi
    end
  end

  resource "python-dateutil" do
    url "https://files.pythonhosted.org/packages/18/39/b3927f3616f6223832f9b760e4208e8a7c7e1dea2b4d9ad7d32a5d214c3a/python_dateutil-4.0.0.tar.gz"
    sha256 "d7295ff14fdc0f92f662100bfb6c551d160ca090f2939f1ec5b9794265c03f06"
  end

  resource "termcolor" do
    url "https://files.pythonhosted.org/packages/ec/5c/8e81131dd555c64be29dd764533d6ad6ea716416f0c8818bf11d2ab87516/termcolor-3.4.0.tar.gz"
    sha256 "06089fbd67abe6b4b3547771a2119880ddec0da03b2649c4462d2b9a94b05af5"
  end

  resource "tzdata" do
    url "https://files.pythonhosted.org/packages/7a/29/6a1391d31cd00ff9e927215a224a880e1e84e826b64ba80a499e51c074d8/tzdata-2026.6.tar.gz"
    sha256 "85d2cd9c09f81f0bb29db27759fc83af4f1e620efb814f8c5bf8b4cc4feece6d"
  end

  deny_network_access!

  def install
    ENV.prepend_path "PATH", formula_opt_libexec("python@3.15")/"bin"

    # Avoid embedding temporary build commands in generated Python bindings.
    inreplace "python/libgrass_interface_generator/ctypesgen/printer_python/defaultheader.py",
              "%(argv)s", "GRASS ctypes interface generator"

    # Resolve compilers at runtime for addon compilation.
    inreplace "python/grass/app/resource_paths.py" do |s|
      s.gsub! 'GRASS_VERSION = "@GRASS_VERSION_NUMBER@"',
              "from shutil import which\n\n" \
              'GRASS_VERSION = "@GRASS_VERSION_NUMBER@"'
      s.gsub! '"@CMAKE_C_COMPILER@"', 'which("cc") or "/usr/bin/cc"'
      s.gsub! '"@CMAKE_CXX_COMPILER@"', 'which("c++") or "/usr/bin/c++"'
    end

    # Look up the manual browser instead of running it, which opens Tips on macOS.
    # Upstream issue: https://github.com/OSGeo/grass/issues/3781
    inreplace "scripts/g.manual/g.manual.py" do |s|
      s.gsub! "import os\n", "import os\nimport shutil\n"
      s.gsub! "grass.find_program(browser)", "shutil.which(browser)"
    end

    # Select the declared Python interpreter independently of the user's PATH.
    inreplace "lib/init/grass.py" do |s|
      s.gsub! "#!/usr/bin/env python3", "#!#{python3}"
      s.gsub! "    find_grass_python_package()", <<~PYTHON.chomp.prepend("    ")
        os.environ["PATH"] = "#{formula_opt_bin("python@3.15")}" + os.pathsep + os.environ.get("PATH", "")
            os.environ.setdefault("GRASS_PYTHON", sys.executable)
            find_grass_python_package()
      PYTHON
    end

    python_resources = buildpath/"python-resources"
    python_resources.mkpath
    licenses = pkgshare/"licenses"

    # Stage pure Python sources without pulling in Hatch build backends.
    resource("python-dateutil").stage do
      python_resources.install "src/dateutil"
      licenses.install "LICENSE" => "python-dateutil.txt"
    end

    resource("termcolor").stage do
      python_resources.install "src/termcolor"
      licenses.install "COPYING.txt" => "termcolor.txt"
    end

    # Install the time zone database and compile psycopg2 against Homebrew libpq.
    ENV.prepend_path "PATH", formula_opt_bin("libpq")
    %w[tzdata psycopg2].each do |name|
      resource(name).stage do
        system python3, "-m", "pip", "install", *std_pip_args(prefix: false),
               "--no-index", "--target=#{python_resources}", "."
      end
    end

    # Supply private Python dependencies during the build as well as at runtime.
    ENV.prepend_path "PYTHONPATH", python_resources

    with_x11 = OS.linux? ? "ON" : "OFF"

    args = %W[
      -DPython3_EXECUTABLE=#{python3}
      -DCBLAS_PKGCONFIG=openblas
      -DLAPACKE_PKGCONFIG=openblas

      -DWITH_BZLIB=ON
      -DWITH_CAIRO=ON
      -DWITH_CBLAS=ON
      -DWITH_DOCS=ON
      -DWITH_DOCS_SITE=ON
      -DWITH_FFTW=ON
      -DWITH_FHS=OFF
      -DWITH_FREETYPE=ON
      -DWITH_GEOS=ON
      -DWITH_GUI=ON
      -DWITH_LAPACKE=ON
      -DWITH_LARGEFILES=ON
      -DWITH_LIBLAS=OFF
      -DWITH_LIBPNG=ON
      -DWITH_LIBSVM=ON
      -DWITH_MYSQL=OFF
      -DWITH_NETCDF=ON
      -DWITH_NLS=ON
      -DWITH_ODBC=ON
      -DWITH_OPENGL=ON
      -DWITH_OPENMP=ON
      -DWITH_PDAL=ON
      -DWITH_POSTGRES=ON
      -DWITH_READLINE=ON
      -DWITH_SQLITE=ON
      -DWITH_TIFF=ON
      -DWITH_X11=#{with_x11}
      -DWITH_ZSTD=ON
    ]

    if OS.mac?
      libomp_include = formula_opt_include("libomp")
      opengl = MacOS.sdk_path/"System/Library/Frameworks/OpenGL.framework"

      args += [
        "-DOPENGL_gl_LIBRARY=#{opengl}",
        "-DOPENGL_glu_LIBRARY=#{opengl}",
        "-DOpenMP_C_FLAGS=-Xpreprocessor -fopenmp",
        "-DOpenMP_CXX_FLAGS=-Xpreprocessor -fopenmp",
        "-DOpenMP_C_LIB_NAMES=omp",
        "-DOpenMP_CXX_LIB_NAMES=omp",
        "-DOpenMP_omp_LIBRARY=#{formula_opt_lib("libomp")}/libomp.dylib",
        "-DOpenMP_C_INCLUDE_DIR=#{libomp_include}",
        "-DOpenMP_CXX_INCLUDE_DIR=#{libomp_include}",
      ]
    end

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # GRASS adds this directory to PYTHONPATH during sessions.
    gisbase = lib/"grass#{version.major}#{version.minor}"
    (gisbase/"etc/python").install python_resources.children

    # Python tools also run outside the launcher, e.g. with grass.script.setup.
    rewrite_shebang detected_python_shebang, *gisbase.glob("{gui/,}scripts/*")

    # Remove compiled files that contain temporary build paths.
    rm_r gisbase.glob("gui/**/__pycache__")

    # Point the built-in fonts at the installed files instead of the build tree.
    # Upstream issue: https://github.com/OSGeo/grass/issues/8588
    inreplace gisbase/"etc/fontcap", buildpath/"build/output/lib"/gisbase.basename, gisbase

    # The CMake build omits this helper, which g.manual needs on macOS.
    # Upstream issue: https://github.com/OSGeo/grass/issues/3781
    (gisbase/"etc").install "lib/init/html_browser_mac.sh" if OS.mac?

    # Homebrew sets these paths only during its own builds, so g.extension needs
    # them too: libpq and libomp are keg-only, and libintl.h comes from gettext
    # on macOS.
    addon_setup = "list(APPEND CMAKE_PREFIX_PATH \"#{formula_opt_prefix("libpq")}\")\n"
    if OS.mac?
      addon_setup += <<~CMAKE
        list(APPEND CMAKE_PREFIX_PATH "#{formula_opt_prefix("libomp")}")
        include_directories(SYSTEM "#{formula_opt_include("gettext")}")
      CMAKE
    end
    inreplace gisbase/"etc/cmake/build_addon.cmake", /\A/, addon_setup
  end

  test do
    (testpath/".grass8").mkpath
    ENV["GRASS_CONFIG_DIR"] = testpath/".grass8"
    ENV["LC_ALL"] = "C"
    ENV["PYTHONNOUSERSITE"] = "1"
    ENV["EXPECTED_GRASS_PYTHON"] = python3
    ENV["EXPECTED_DATEUTIL_VERSION"] = resource("python-dateutil").version.to_s
    ENV["GRASS_ADDON_BASE"] = testpath/"addons"
    ENV.delete("PYTHONPATH")

    # Verify startup without relying on the user's shell configuration.
    output = shell_output(
      "env PATH=/usr/bin:/bin:/usr/sbin:/sbin #{bin}/grass --version",
    )
    assert_match version.to_s, output

    output = shell_output(
      "#{bin}/grass --tmp-project EPSG:4326 --exec g.proj -p",
    )
    assert_match "WGS 84", output

    (testpath/"test.py").write <<~PYTHON
      import os
      import subprocess
      import sys
      from datetime import datetime
      from importlib.resources import files
      from pathlib import Path
      from zoneinfo import ZoneInfo

      import dateutil
      import grass.script as gs
      import numpy as np
      import psycopg2
      import psycopg2.extras
      import termcolor
      import tzdata
      from PIL import Image
      from dateutil import tz
      from grass.imaging.operations import invert_image_colors
      from grass.script import array as garray
      from grass.script.setup import set_gui_path
      from grass.pygrass.raster import RasterRow
      from grass.temporal import core as temporal_core
      from grass.temporal.datetime_math import check_datetime_string

      # Runtime interpreter and the Python PostgreSQL backend.
      assert os.path.realpath(sys.executable) == os.path.realpath(
          os.environ["EXPECTED_GRASS_PYTHON"]
      )
      assert psycopg2.extensions.libpq_version() > 0
      assert psycopg2.Error in temporal_core.db_errors
      gisbase = Path(os.environ["GISBASE"]).resolve()
      for module in (dateutil, psycopg2, termcolor, tzdata):
          assert Path(module.__file__).resolve().is_relative_to(gisbase)
      assert dateutil.__version__ == os.environ["EXPECTED_DATEUTIL_VERSION"]
      assert files("tzdata.zoneinfo").joinpath("Europe", "Amsterdam").is_file()

      # Raster calculation and statistics.
      gs.run_command("g.region", n=10, s=0, e=10, w=0, res=1)
      gs.run_command("r.mapcalc", expression="sample = row() + col()")
      stats = gs.parse_command("r.univar", flags="g", map="sample")
      assert int(stats["n"]) == 100
      assert float(stats["min"]) == 2
      assert float(stats["max"]) == 20
      assert float(stats["mean"]) == 11

      # NumPy and native PyGRASS raster access.
      data = garray.array(mapname="sample")
      assert data.shape == (10, 10)
      assert np.isclose(data.mean(), 11)
      with RasterRow("sample") as raster:
          row = raster[0]
          assert int(row[0]) == 2
          assert int(row[9]) == 11

      # Compare serial and parallel neighborhood computations.
      for nprocs, name in ((1, "serial"), (2, "parallel")):
          gs.run_command(
              "r.neighbors", input="sample", output=name, size=3,
              method="average", nprocs=nprocs, memory=16,
          )
      serial = garray.array(mapname="serial")
      parallel = garray.array(mapname="parallel")
      np.testing.assert_allclose(serial, parallel)
      np.testing.assert_allclose(parallel[1:-1, 1:-1], data[1:-1, 1:-1])

      # Vector topology.
      gs.run_command("r.to.vect", input="sample", output="points", type="point")
      topology = gs.parse_command("v.info", flags="t", map="points")
      assert int(topology["points"]) == 100

      # Check that binaries load PDAL, libsvm, FFTW and OpenGL. NVIZ rendering
      # requires graphics services unavailable in some sandboxed CI environments.
      for tool in (
          "r.in.pdal",
          "i.svm.train",
          "i.fft",
          "m.nviz.image",
          "m.nviz.script",
      ):
          subprocess.run(
              [tool, "--interface-description"],
              check=True,
              stdout=subprocess.DEVNULL,
          )

      # GEOS-enabled buffering.
      gs.run_command("v.buffer", input="points", output="buffers", distance=0.4)
      buffers = gs.parse_command("v.info", flags="t", map="buffers")
      assert int(buffers["areas"]) > 0

      # Cairo rendering.
      render_env = {
          **os.environ,
          "GRASS_RENDER_IMMEDIATE": "cairo",
          "GRASS_RENDER_FILE": "map.png",
      }
      gs.run_command("d.rast", map="sample", env=render_env)
      with Image.open("map.png") as image:
          assert image.format == "PNG"
          assert image.width > 0 and image.height > 0
          image.verify()

      # Text in a built-in font, which stays blank if fontcap has wrong paths.
      text_env = {**render_env, "GRASS_RENDER_FILE": "text.png"}
      gs.run_command("d.text", text="GRASS", size=20, color="black", font="romans", env=text_env)
      with Image.open("text.png") as image:
          darkest, lightest = image.convert("L").getextrema()
          assert darkest < lightest

      # GDAL GeoTIFF round trip.
      gs.run_command("r.out.gdal", input="sample", output="sample.tif", format="GTiff")
      gs.run_command("r.in.gdal", input="sample.tif", output="imported")
      imported = garray.array(mapname="imported")
      np.testing.assert_array_equal(data, imported)

      # Headless GRASS imaging via Pillow.
      Image.new("RGB", (2, 2), (10, 20, 30)).save("image.png")
      invert_image_colors("image.png", "inverted.png")
      with Image.open("inverted.png") as image:
          assert image.getpixel((0, 0)) == (245, 235, 225)

      # Three-dimensional raster and NetCDF export.
      gs.run_command("g.region", b=0, t=2, res3=1, tbres=1)
      gs.run_command("r3.mapcalc", expression="volume = row() + col() + depth()")
      gs.run_command("r3.out.netcdf", input="volume", output="volume.nc")

      # Dateutil offset parsing and named time zones.
      timestamp = check_datetime_string("2026-01-01T12:00:00+01:00")
      assert isinstance(timestamp, datetime)
      assert timestamp.utcoffset().total_seconds() == 3600
      amsterdam = tz.gettz("Europe/Amsterdam")
      assert amsterdam is not None
      assert datetime(2026, 7, 1, tzinfo=amsterdam).utcoffset() == datetime(
          2026, 7, 1, tzinfo=ZoneInfo("Europe/Amsterdam")
      ).utcoffset()

      # Temporal GIS and SQLite-backed space-time datasets.
      gs.run_command("r.mapcalc", expression="sample_next = sample + 1")
      gs.run_command(
          "t.create", type="strds", output="series", temporaltype="absolute",
          title="Test series", description="Temporal integration test",
      )
      gs.run_command(
          "t.register", flags="i", type="raster", input="series",
          maps="sample,sample_next", start="2026-01-01", increment="1 day",
      )
      info = gs.parse_command("t.info", format="shell", type="strds", input="series")
      assert int(info["number_of_maps"]) == 2
      assert "2026-01-01" in info["start_time"]
      assert "2026-01-03" in info["end_time"]

      # Module discovery.
      modules = gs.read_command("g.search.modules", flags="g", keyword="raster").splitlines()
      assert "r.mapcalc" in modules
      assert "r.univar" in modules
      assert "r.out.gdal" in modules

      # Colourized module discovery using termcolor.
      color_env = os.environ.copy()
      color_env.pop("NO_COLOR", None)
      color_env.pop("ANSI_COLORS_DISABLED", None)
      color_env["FORCE_COLOR"] = "1"
      colored = gs.read_command("g.search.modules", flags="c", keyword="raster", env=color_env)
      assert "r.mapcalc" in colored
      assert chr(27) + "[" in colored

      # GUI menus load with wxPython, without opening a window.
      set_gui_path()
      from lmgr.menudata import LayerManagerMenuData
      assert LayerManagerMenuData().GetModel().root.children

      print("GRASS integration test passed")
    PYTHON

    # Use a minimal PATH, so that another python3 is found if ours is not first.
    output = shell_output(
      "env PATH=/usr/bin:/bin:/usr/sbin:/sbin " \
      "#{bin}/grass --tmp-project EPSG:3857 --exec python3 #{testpath}/test.py",
    )
    assert_match "GRASS integration test passed", output

    # Verify the exported dimensions, variable and all voxel values.
    output = shell_output("#{formula_opt_bin("netcdf")}/ncdump -v volume volume.nc")
    assert_match(/\bx\s*=\s*10\s*;/, output)
    assert_match(/\by\s*=\s*10\s*;/, output)
    assert_match(/\bz\s*=\s*2\s*;/, output)
    assert_match(/(?:float|double) volume\(z, y, x\)/, output)
    values = output[/^\s*volume\s*=\s*([^;]+);/m, 1]
    refute_nil values
    expected = (1..2).flat_map do |depth|
      (1..10).flat_map do |row|
        (1..10).map { |col| depth + row + col }
      end
    end
    assert_equal expected, values.split(",").map { |value| Float(value.strip) }

    gisbase = lib/"grass#{version.major}#{version.minor}"
    assert_path_exists gisbase/"gui/wxpython/xml/module_items.xml"
    assert_path_exists gisbase/"gui/wxpython/xml/module_items.dtd"
    %w[r.mapcalc g.extension m.nviz.image m.nviz.script].each do |name|
      assert_path_exists gisbase/"docs/man/man1/#{name}.1"
      assert_path_exists gisbase/"docs/html/#{name}.html"
      assert_path_exists gisbase/"docs/mkdocs/site/#{name}.html"
    end

    # Build and run a native addon from local sources, without network access.
    addon = testpath/"g.brewtest"
    addon.mkpath
    (addon/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.22)
      project(g.brewtest C)
      include(build_addon)
      build_addon(g.brewtest SOURCES main.c GRASSLIBS gis NO_DOCS)
    CMAKE
    (addon/"main.c").write <<~C
      #include <stdio.h>
      #include <stdlib.h>
      #include <grass/gis.h>
      #include <grass/glocale.h>

      int main(int argc, char **argv)
      {
          struct GModule *module;
          G_gisinit(argv[0]);
          module = G_define_module();
          module->description = "Test the installed GRASS GIS library.";
          G_add_keyword("general");
          if (G_parser(argc, argv))
              return EXIT_FAILURE;
          puts(G_mapset());
          return EXIT_SUCCESS;
      }
    C

    # Use only the search paths that a normal user session would have.
    %w[CMAKE_PREFIX_PATH CPATH CPPFLAGS CFLAGS LDFLAGS].each { |var| ENV.delete(var) }

    system bin/"grass", "--tmp-project", "EPSG:3857", "--exec", "g.extension",
           "extension=g.brewtest", "url=#{addon}", "prefix=#{testpath}/addons"
    assert_path_exists testpath/"addons/bin/g.brewtest"
    output = shell_output("#{bin}/grass --tmp-project EPSG:3857 --exec #{testpath}/addons/bin/g.brewtest")
    assert_equal "PERMANENT", output.strip
  end
end
