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
    rebuild 1
    manifest_sha256 "62fc9d357b14bcdf25d6bc9e63930def6eebc70c7ce424da363ba478627a3170"
    sha256               arm64_golden_gate: "a8b9fd33b2c0cb139292c3dabd1817f08797ee8f8750fd2a68d91811d66e2774"
    sha256               arm64_tahoe:       "0f6c7442f30cb410236bee0426c901c4be1036e0d09a1f64f34090b4df7c0bd4"
    sha256               arm64_sequoia:     "a066e465c456ee67344fc35df45d04b686ef3c1f2821dda3dbf18a408026176d"
    sha256               arm64_linux:       "6d7e19ac9ab30c3ac751a875dffc9313e3557605840adc08615ef6218d7c3991"
    sha256 cellar: :any, x86_64_linux:      "9bb94f85747d38a697d87bc64278bd95b01285fec56a4bdc8bd9ca819b5af9c6"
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
