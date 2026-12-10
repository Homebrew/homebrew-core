class Dartsim < Formula
  desc "Dynamic Animation and Robotics Toolkit"
  homepage "https://dartsim.github.io/"
  url "https://github.com/dartsim/dart/archive/refs/tags/v6.20.4.tar.gz"
  sha256 "e8ea697477d15f2f2f4f6fb1f8c0a7461a416d05018df687f6d03f3fd50154c5"
  license "BSD-2-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3f584ce3501bf8707532abd675fcc8d31408c4de2ff6396caf0991594dd323d7"
    sha256               arm64_golden_gate: "7ba9771a3e0ece0f5347c679bb3a54ac0fdac9dcd21b6c1d3445fd7ee040d033"
    sha256               arm64_tahoe:       "7f224909f2fff23b08fcb6f674a7d0f6730d0403a19a7ed6a4ff5fd012f7a8d2"
    sha256               arm64_sequoia:     "5d0fded2c92972a905cd6801c33c02636803dfe61184a752d31efe35bac7aa18"
    sha256               arm64_linux:       "e7b05cf648cca4d7bfffe9c837507fb6600e1e7d27cc0354e106841e355aa247"
    sha256 cellar: :any, x86_64_linux:      "dc590853539dd010bb21a34966c2318aa063851eac145960cfaf7f02e2b93d5f"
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
    depends_on "mesa"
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
