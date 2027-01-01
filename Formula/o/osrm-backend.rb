class OsrmBackend < Formula
  desc "High performance routing engine"
  homepage "https://project-osrm.org/"
  url "https://github.com/Project-OSRM/osrm-backend/archive/refs/tags/v26.11.0.tar.gz"
  sha256 "d08387e3cb2faad4acdcfaca6ebdacc7faab16e73662c2a6a9558b7450908372"
  license "BSD-2-Clause"
  revision 1
  head "https://github.com/Project-OSRM/osrm-backend.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "31f4118fac9f3a7731ffce8995c43ccdc360bfe0093122eeb29d201342c7c37b"
    sha256 cellar: :any, arm64_golden_gate: "3229fabe69f0f6462ec81df828218ec4fb3147baa0f5b45b606700f4e26e2bd0"
    sha256 cellar: :any, arm64_tahoe:       "2adbf6079bd1bb8191697a250813a257493159c2e463531db5bc2f864bda5549"
    sha256 cellar: :any, arm64_sequoia:     "503b80639a1e5883de55569eb710bc985b61a53772851df1cdc6ef83fd6f6413"
    sha256 cellar: :any, arm64_linux:       "7ee3320218809460fc2f5bf3530cf8924fa123ada2d180d2ed45dfcf553d025b"
    sha256 cellar: :any, x86_64_linux:      "1bb8deb9f2df755168b831fc4006989a2bf48f06504d33f9d3c25e8067f66626"
  end

  depends_on "cmake" => :build
  depends_on "flatbuffers" => :build
  depends_on "fmt" => :build
  depends_on "libosmium" => :build
  depends_on "pkgconf" => :build
  depends_on "protozero" => :build
  depends_on "rapidjson" => :build
  depends_on "sol2" => :build
  depends_on "vtzero" => :build

  depends_on "boost"
  depends_on "libarchive"
  depends_on "lua"
  depends_on "tbb"

  uses_from_macos "bzip2"
  uses_from_macos "expat"

  on_macos do
    depends_on "llvm" => :build if DevelopmentTools.clang_build_version <= 1600
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  fails_with :clang do
    build 1600
    cause "Requires C+++20 support for `std::atomic_ref`"
  end

  fails_with :gcc do
    version "11"
    cause <<~CAUSE
      /usr/include/c++/11/type_traits:987:52: error: static assertion failed: template argument must be a complete class or an unbounded array
        static_assert(std::__is_complete_or_unbounded(__type_identity<_Tp>{}),
    CAUSE
  end

  resource "gauche" do
    url "https://github.com/Project-OSRM/gauche-rs/archive/b1c3af3029975ddbe573bad874c4520db77321d0.tar.gz"
    version "b1c3af3029975ddbe573bad874c4520db77321d0"
    sha256 "8b0e810d1b54285bb78a81050e0954ff70f4d6f8a67f84f4c9771c713f80ac08"

    livecheck do
      url "https://raw.githubusercontent.com/Project-OSRM/osrm-backend/v#{LATEST_VERSION}/vcpkg-overlay-ports/gauche/portfile.cmake"
      regex(/^\s*REF\s+(\h{40})$/i)
    end
  end

  deny_network_access!

  def install
    resource("gauche").stage do
      system "cmake", "-S", "cpp", "-B", "build",
                      "-DBUILD_SHARED_LIBS=OFF",
                      "-DCMAKE_POSITION_INDEPENDENT_CODE=ON",
                      "-DGAUCHE_BUILD_EXAMPLES=OFF",
                      *std_cmake_args(install_prefix: buildpath/"gauche")
      system "cmake", "--build", "build"
      system "cmake", "--install", "build"
    end

    lua = Formula["lua"]
    luaversion = lua.version.major_minor
    lua_library = lua.opt_lib/shared_library("liblua", luaversion.to_s)

    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DENABLE_CCACHE=OFF
      -DLUA_INCLUDE_DIR=#{lua.opt_include}/lua#{luaversion}
      -DLUA_LIBRARY=#{lua_library}
      -Dgauche_DIR=#{buildpath}/gauche/lib/cmake/gauche
      -DCMAKE_CXX_FLAGS=-I#{buildpath}/gauche/include
    ]
    # Reduce overlinking to xz and zstd
    args += %w[EXE SHARED].map { |type| "-DCMAKE_#{type}_LINKER_FLAGS=-Wl,-dead_strip_dylibs" } if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    pkgshare.install "profiles"
  end

  test do
    node1 = 'visible="true" version="1" changeset="676636" timestamp="2008-09-21T21:37:45Z"'
    node2 = 'visible="true" version="1" changeset="323878" timestamp="2008-05-03T13:39:23Z"'
    node3 = 'visible="true" version="1" changeset="323878" timestamp="2008-05-03T13:39:23Z"'

    (testpath/"test.osm").write <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <osm version="0.6">
       <bounds minlat="54.0889580" minlon="12.2487570" maxlat="54.0913900" maxlon="12.2524800"/>
       <node id="1" lat="54.0901746" lon="12.2482632" user="a" uid="46882" #{node1}/>
       <node id="2" lat="54.0906309" lon="12.2441924" user="a" uid="36744" #{node2}/>
       <node id="3" lat="52.0906309" lon="12.2441924" user="a" uid="36744" #{node3}/>
       <way id="10" user="a" uid="55988" visible="true" version="5" changeset="4142606" timestamp="2010-03-16T11:47:08Z">
        <nd ref="1"/>
        <nd ref="2"/>
        <tag k="highway" v="unclassified"/>
       </way>
      </osm>
    XML

    (testpath/"tiny-profile.lua").write <<~LUA
      function way_function (way, result)
        result.forward_mode = mode.driving
        result.forward_speed = 1
      end
    LUA

    safe_system bin/"osrm-extract", "test.osm", "--profile", "tiny-profile.lua"
    safe_system bin/"osrm-contract", "test.osrm"
    assert_path_exists testpath/"test.osrm.names", "osrm-extract generated no output!"
  end
end
