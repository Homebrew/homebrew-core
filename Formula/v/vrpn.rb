class Vrpn < Formula
  desc "Virtual reality peripheral network"
  homepage "https://github.com/vrpn/vrpn/wiki"
  # Avoid git checkout which pulls in bundled libraries as submodules
  url "https://github.com/vrpn/vrpn/archive/refs/tags/v07.42.tar.gz"
  sha256 "88be558f01d4d82d470a58030a1dc0a3301fc8126d4ec4c32ad9573d9d9f5203"
  license "BSL-1.0"
  head "https://github.com/vrpn/vrpn.git", branch: "master"

  bottle do
    manifest_sha256 "b380b914edece5114afc05e3d82201dabab80f762c443e0677d7f258f4628c2f"
    sha256 cellar: :any, arm64_golden_gate: "aac3dd685af24de197d08753663083649c02ca7e859e05340e3e914c90dc0d3f"
    sha256 cellar: :any, arm64_tahoe:       "4cbbbea3fc7436cb1549dcd9d43c0a894efc0ad33e9dfaeb213ecbe7bfd54ad6"
    sha256 cellar: :any, arm64_sequoia:     "aea9ab2d271b342c3c934d0f72418ff45ea6f3a2698979e87f0d006aec49e53e"
    sha256 cellar: :any, arm64_linux:       "18382652388708fcdce841a6bc4332ebde62a5d599690ae7aac5a580adc7ab04"
    sha256 cellar: :any, x86_64_linux:      "bd73758cfe530e6185082cd3f824e4313729052f437aee78bea62ceeb039e4c7"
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
