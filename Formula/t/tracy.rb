class Tracy < Formula
  desc "Real-time, nanosecond resolution frame profiler"
  homepage "https://tracy.nereid.pl/"
  # NOTE: Do not report issues with dependencies upstream as they only support
  # vendored dependencies, see https://github.com/wolfpld/tracy/issues/1079
  url "https://github.com/wolfpld/tracy/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "a76f40ad734dcbf1f0fcb9b010b20be7aa61799ccd1f0cfd9204d741055625a4"
  license "BSD-3-Clause"

  bottle do
    rebuild 2
    manifest_sha256 "308f2e5b53ba68a8390c18896119bfcce4ff3efc8b4d50141a01204b6eb5899d"
    sha256 cellar: :any, arm64_golden_gate: "e918d27b85e51a63413cb154a1be01c19ce637d883abebe1a93766bc6f5c99a2"
    sha256 cellar: :any, arm64_tahoe:       "51d14df7163ad55e2628a2f5ad6461430735b0be46f47d8b62c22c93e7306a1e"
    sha256 cellar: :any, arm64_sequoia:     "69233a04a3d5f9800ee4c78087357227bdfcb81df0e6a828f49db8c396d3aea2"
    sha256 cellar: :any, arm64_linux:       "64e9afb2f32d40ba4674de42de02beabf4ac538f9151c56d58e7353688994eb5"
    sha256 cellar: :any, x86_64_linux:      "bbabb3b80023fb63a916e06c10a5e1357a51c8c936d1a178cdec22c9f2bd734d"
  end

  depends_on "cmake" => :build
  depends_on "nlohmann-json" => :build
  depends_on "pandoc" => :build
  depends_on "pkgconf" => :build
  depends_on "aklomp-base64"
  # TODO: depends_on "capstone"
  depends_on "freetype"
  depends_on "md4c"
  depends_on "nativefiledialog-extended"
  depends_on "pugixml"
  depends_on "tidy-html5"
  depends_on "zstd"

  uses_from_macos "python" => :build
  uses_from_macos "curl"

  on_macos do
    depends_on "glfw"
  end

  on_linux do
    depends_on "wayland-protocols" => :build
    depends_on "dbus"
    depends_on "libglvnd"
    depends_on "libxkbcommon"
    depends_on "tbb"
    depends_on "wayland"
  end

  conflicts_with "tracy-genomics", because: "both install `tracy` binaries"

  resource "capstone" do
    url "https://github.com/capstone-engine/capstone/releases/download/6.0.0-Alpha11/capstone-6.0.0-Alpha11.tar.xz"
    sha256 "9883a30a139142caaa01694b1cb0f5e2fee6f029f10c60140a03ff1446ddc988"

    livecheck do
      url "https://raw.githubusercontent.com/wolfpld/tracy/refs/tags/v#{LATEST_VERSION}/cmake/vendor.cmake"
      regex(/capstone\s+GIT_TAG\s+v?(\d+(?:\.\d+)+(?:-\w+)?)/i)
    end
  end

  resource "PPQSort" do
    url "https://github.com/GabTux/PPQSort/archive/refs/tags/v1.0.6.tar.gz"
    sha256 "12d9c05363fa3d36f4916a78f1c7e237748dfe111ef44b8b7a7ca0f3edad44da"

    livecheck do
      url "https://raw.githubusercontent.com/wolfpld/tracy/refs/tags/v#{LATEST_VERSION}/cmake/vendor.cmake"
      regex(/PPQSort\s+VERSION\s+v?(\d+(?:\.\d+)+)/i)
    end
  end

  resource "PPQSort-CPM.cmake" do
    url "https://github.com/cpm-cmake/CPM.cmake/releases/download/v0.38.7/CPM.cmake"
    sha256 "83e5eb71b2bbb8b1f2ad38f1950287a057624e385c238f6087f94cdfc44af9c5"

    livecheck do
      url "https://raw.githubusercontent.com/wolfpld/tracy/refs/tags/v#{LATEST_VERSION}/cmake/vendor.cmake"
      regex(/CPM_DOWNLOAD_VERSION\s+v?(\d+(?:\.\d+)+)/i)
      strategy :page_match do |page, regex|
        ppqsort_version = page[/PPQSort\s+VERSION\s+v?(\d+(?:\.\d+)+)/i, 1]
        next if ppqsort_version.blank?

        url = "https://raw.githubusercontent.com/GabTux/PPQSort/refs/tags/v#{ppqsort_version}/cmake/CPM.cmake"
        Homebrew::Livecheck::Strategy.page_content(url)[:content]&.[](regex, 1)
      end
    end
  end

  resource "PackageProject.cmake" do
    url "https://github.com/TheLartians/PackageProject.cmake/archive/refs/tags/v1.11.1.tar.gz"
    sha256 "63f07c6814e9e39e0a21131be0a8093507bd9b0c5d3ff6ca113cb890a26f6ed2"

    livecheck do
      url "https://raw.githubusercontent.com/wolfpld/tracy/refs/tags/v#{LATEST_VERSION}/cmake/vendor.cmake"
      regex(%r{"gh:TheLartians/PackageProject\.cmake@v?(\d+(?:\.\d+)+)"}i)
      strategy :page_match do |page, regex|
        ppqsort_version = page[/PPQSort\s+VERSION\s+v?(\d+(?:\.\d+)+)/i, 1]
        next if ppqsort_version.blank?

        url = "https://raw.githubusercontent.com/GabTux/PPQSort/refs/tags/v#{ppqsort_version}/CMakeLists.txt"
        Homebrew::Livecheck::Strategy.page_content(url)[:content]&.[](regex, 1)
      end
    end
  end

  resource "ImGui" do
    url "https://github.com/ocornut/imgui/archive/refs/tags/v1.93.1-docking.tar.gz"
    sha256 "055a0b9023905e7ad9c0852706a7b19ca4cc8a34e56f4b25732edb9d8efda961"

    livecheck do
      url "https://raw.githubusercontent.com/wolfpld/tracy/refs/tags/v#{LATEST_VERSION}/cmake/vendor.cmake"
      regex(/imgui\s+GIT_TAG\s+v?(\d+(?:\.\d+)+)/i)
    end
  end

  deny_network_access!

  def install
    staging_prefix = buildpath/"brew"
    ENV.prepend_path "CMAKE_PREFIX_PATH", staging_prefix
    ENV["CPM_USE_LOCAL_PACKAGES"] = "ON"
    ENV["CPM_SOURCE_CACHE"] = cpm_cache = buildpath/"cpm-cache"

    # Upstream only allows vendored deps so add some workarounds to use brew formulae instead
    inreplace "cmake/manual.cmake", /PANDOC_VERSION [\d.]+\)/, "PANDOC_VERSION #{Formula["pandoc"].version})"
    inreplace "cmake/server.cmake", " libzstd ", " zstd::libzstd_shared "
    inreplace "cmake/vendor.cmake", /NAME json$/, "NAME nlohmann_json"
    inreplace "cmake/vendor.cmake", /NAME nfd$/,
              "NAME nfd\n            VERSION #{Formula["nativefiledialog-extended"].version}"

    # md4c does not install a CMake package version file, so use pkg-config.
    (staging_prefix/"Findmd4c.cmake").write <<~CMAKE
      find_package(PkgConfig REQUIRED)
      pkg_check_modules(md4c REQUIRED IMPORTED_TARGET md4c)
      add_library(md4c ALIAS PkgConfig::md4c)
      include(FindPackageHandleStandardArgs)
      find_package_handle_standard_args(md4c REQUIRED_VARS md4c_LIBRARIES VERSION_VAR md4c_VERSION)
    CMAKE

    # Workaround to bypass upstream vendoring tidy-html5 by adding a find module
    (staging_prefix/"Findtidy.cmake").write <<~CMAKE
      find_package(PkgConfig REQUIRED)
      pkg_check_modules(tidy REQUIRED IMPORTED_TARGET tidy)
      add_library(tidy-static ALIAS PkgConfig::tidy)
      include(FindPackageHandleStandardArgs)
      find_package_handle_standard_args(tidy REQUIRED_VARS tidy_LIBRARIES VERSION_VAR tidy_VERSION)
    CMAKE

    odie "Try replacing capstone resource with dependency!" if Formula["capstone"].stable.version >= "6.0.0"
    args = %W[
      -DDOWNLOAD_CAPSTONE=ON
      -DDOWNLOAD_FREETYPE=OFF
      -DDOWNLOAD_GLFW=OFF
      -DDOWNLOAD_LIBCURL=OFF
      -DDOWNLOAD_PUGIXML=OFF
      -DCMAKE_MODULE_PATH=#{staging_prefix}
      -DFETCHCONTENT_FULLY_DISCONNECTED=ON
      -DHOMEBREW_ALLOW_FETCHCONTENT=ON
      -DNO_CCACHE=ON
    ]
    resources.each do |r|
      if r.name == "PPQSort-CPM.cmake"
        r.stage { (cpm_cache/"cpm").install Dir["*"].first => "CPM_#{r.version}.cmake" }
      else
        r.stage("vendor/#{r.name}")
        args << "-DCPM_#{r.name}_SOURCE=#{buildpath}/vendor/#{r.name}"
      end
    end

    # `monitor` uses Linux `perf_event` APIs and is unguarded upstream
    skip_dirs = %w[python test]
    skip_dirs << "monitor" if OS.mac?

    buildpath.each_child do |child|
      next unless child.directory?
      next unless (child/"CMakeLists.txt").exist?
      next if skip_dirs.include?(child.basename.to_s)

      # Workaround to link to shared nativefiledialog-extended. Upstream only supports vendored libs
      extra_args = ["-DCMAKE_EXE_LINKER_FLAGS=-lobjc"] if OS.mac? && child.basename.to_s == "profiler"

      system "cmake", "-S", child, "-B", child/"build", *args, *extra_args, *std_cmake_args
      system "cmake", "--build", child/"build"
      bin.install child.glob("build/tracy-*").select { |path| path.file? && path.executable? }
    end

    system "cmake", "-S", ".", "-B", "build", "-DBUILD_SHARED_LIBS=ON", "-DTRACY_ENABLE=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    bin.install_symlink "tracy-profiler" => "tracy"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <tracy/Tracy.hpp>
      #include <iostream>
      int main() {
        ZoneScoped;
        FrameMark;
        std::cout << "instrumented client" << std::endl;
      }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++17", "-DTRACY_ENABLE", "-DTRACY_IMPORTS", "-I#{include}/tracy",
           "-L#{lib}", "-lTracyClient", "-pthread", "-o", "test"
    assert_equal "instrumented client", shell_output("./test").strip

    assert_match "Tracy Profiler #{version}", shell_output("#{bin}/tracy --help")
  end
end
