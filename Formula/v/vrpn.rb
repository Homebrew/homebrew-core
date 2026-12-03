class Vrpn < Formula
  desc "Virtual reality peripheral network"
  homepage "https://github.com/vrpn/vrpn/wiki"
  # Avoid git checkout which pulls in bundled libraries as submodules
  url "https://github.com/vrpn/vrpn/archive/refs/tags/v07.40.tar.gz"
  sha256 "1c53e5365ea108d414e52784fc59b71afc828a92aa43e053000b42e21c153a2d"
  license "BSL-1.0"
  head "https://github.com/vrpn/vrpn.git", branch: "master"

  bottle do
    manifest_sha256 "a0cd8c675b6709ea5f4ff0d894af16bb49c2641db9ce16aaa2e44b531d5104c7"
    sha256 cellar: :any, arm64_golden_gate: "8176db78eed204e99ca22d38bf66b1f7af46863d7870ea2c2f9cec4d13554e3c"
    sha256 cellar: :any, arm64_tahoe:       "9c2fc2e04a103dab5f8c82e4213e0517124d0e1860ce908bd8945df243004e38"
    sha256 cellar: :any, arm64_sequoia:     "1db4766ffbec8e6cd783d98c382cc2f2827e0c816ca9a6abf46e17c0c9a38fab"
    sha256 cellar: :any, arm64_linux:       "389fc416a7d5b0560d36a990ad67c7c0d215ddb44661b88b77958f794b22d27f"
    sha256 cellar: :any, x86_64_linux:      "5aa55d111d9c1f6a54b479754c174f553768c77590a3f6ea83041e217038755b"
  end

  depends_on "cmake" => :build
  depends_on "hidapi"
  depends_on "jsoncpp"
  depends_on "libusb" # for HID support

  allow_network_access! :test

  def install
    # Workaround for jsoncpp_lib resulting in jsoncpp_lib-NOTFOUND which may be
    # a side effect of switching the `jsoncpp` build to meson.
    inreplace "cmake/FindJsonCpp.cmake",
              "set(JSONCPP_LIBRARY ${JSONCPP_IMPORTED_LIBRARY})",
              "set(JSONCPP_LIBRARY \"#{formula_opt_lib("jsoncpp")}/#{shared_library("libjsoncpp")}\")"

    args = %w[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_CXX_STANDARD=11
      -DVRPN_BUILD_CLIENTS=OFF
      -DVRPN_BUILD_JAVA=OFF
      -DVRPN_BUILD_PYTHON=OFF
      -DVRPN_BUILD_PYTHON_HANDCODED_3X=OFF
      -DVRPN_USE_LOCAL_HIDAPI=OFF
      -DVRPN_USE_LOCAL_JSONCPP=OFF
      -DVRPN_USE_WIIUSE=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <vrpn_Analog.h>
      int main() {
        vrpn_Analog_Remote *analog = new vrpn_Analog_Remote("Tracker0@localhost");
        if (analog) {
          std::cout << "vrpn_Analog_Remote created successfully!" << std::endl;
          delete analog;
          return 0;
        }
        return 1;
      }
    CPP

    system ENV.cxx, "test.cpp", "-o", "test", "-I#{include}", "-L#{lib}", "-lvrpn"
    system "./test"

    system bin/"vrpn_server", "-h"
  end
end
