class Dartsim < Formula
  desc "Dynamic Animation and Robotics Toolkit"
  homepage "https://dartsim.github.io/"
  url "https://github.com/dartsim/dart/archive/refs/tags/v6.20.6.tar.gz"
  sha256 "a26910c9cad076854b4da019965351ef9fc1d51a1cbf39af072f586c73572204"
  license "BSD-2-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "38b31926748911e97ccc023b4f157bb2f712ca7ebf38d8b04c0ded558f985306"
    sha256               arm64_golden_gate: "2b3fa1dd6b334d11c077677a9ca84754eafea01c2b325ffccadad873aabb93ed"
    sha256               arm64_tahoe:       "84b3f888650b8fa99550ee31060ed0966ea7543063876a133b397fbd477b0146"
    sha256               arm64_sequoia:     "83bdb19a4415e68765ee26db4e514d6eb99634b29f551d677970f25b2b3e2ae1"
    sha256               arm64_linux:       "ad5dd9b2c6dd80fc476314e4f380cade199322a35b0cb30582617a9401478db5"
    sha256 cellar: :any, x86_64_linux:      "b0eb0200aa535200dbd24323bc230513a507af6b25d46b0f539369fbc057a898"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "pkgconf" => :build

  depends_on "assimp"
  depends_on "bullet"
  depends_on "eigen" => :no_linkage
  depends_on "fcl"
  depends_on "fmt"
  depends_on "libccd"
  depends_on "octomap"
  depends_on "ode"
  depends_on "open-scene-graph"
  depends_on "spdlog" => :no_linkage
  depends_on "tinyxml2"
  depends_on "urdfdom"

  uses_from_macos "python" => :build

  on_linux do
    depends_on "libglvnd"
  end

  # Keep DART's bundled ImGui compatibility patches without downloading during CMake.
  resource "imgui" do
    url "https://github.com/ocornut/imgui/archive/refs/tags/v1.92.8.tar.gz"
    sha256 "fecb33d33930e12ff53a34064e9d3a06c8f7c3e04408f14cd36c80e3faac863b"

    livecheck do
      url "https://raw.githubusercontent.com/dartsim/dart/refs/tags/v#{LATEST_VERSION}/dart/gui/imgui/CMakeLists.txt"
      regex(/set\(IMGUI_TARGET_VERSION\s+"v?(\d+(?:\.\d+)+)"\)/i)
    end
  end

  deny_network_access!

  def install
    resource("imgui").stage buildpath/"imgui"

    # FIXME: octomap 2 only accepts 2.0.x version requests, so drop the 1.9.7 minimum until DART supports octomap 2
    inreplace "cmake/DARTFindoctomap.cmake", "find_package(octomap 1.9.7 ", "find_package(octomap "

    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DDART_BUILD_DARTPY=OFF
      -DDART_ENABLE_SIMD=OFF
      -DFETCHCONTENT_SOURCE_DIR_DART_IMGUI=#{buildpath}/imgui
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Clean up the build file garbage that has been installed.
    rm_r Dir["#{share}/doc/dart/**/CMakeFiles/"]
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <dart/dart.hpp>
      int main() {
        auto world = std::make_shared<dart::simulation::World>();
        assert(world != nullptr);
        return 0;
      }
    CPP
    (testpath/"CMakeLists.txt").write <<-CMAKE
      cmake_minimum_required(VERSION 3.22.1 FATAL_ERROR)
      find_package(DART QUIET REQUIRED CONFIG)
      add_executable(test_cmake test.cpp)
      target_link_libraries(test_cmake dart)
    CMAKE
    system ENV.cxx, "test.cpp", "-I#{formula_opt_include("eigen")}/eigen3",
                    "-I#{include}", "-L#{lib}", "-ldart",
                    "-L#{formula_opt_lib("assimp")}", "-lassimp",
                    "-L#{formula_opt_lib("libccd")}", "-lccd",
                    "-L#{formula_opt_lib("fcl")}", "-lfcl",
                    "-std=c++17", "-o", "test"
    system "./test"
    system "cmake", "-S", ".", "-B", "build"
    system "cmake", "--build", "build"
    system "build/test_cmake"
  end
end
