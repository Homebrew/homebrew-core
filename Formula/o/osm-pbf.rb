class OsmPbf < Formula
  desc "Tools related to PBF (an alternative to XML format)"
  homepage "https://wiki.openstreetmap.org/wiki/PBF_Format"
  url "https://github.com/openstreetmap/OSM-binary/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "18ec63e28a42073db62e8fb59134b8bd410c29e8eb1d8ec1759efc9501fbf41a"
  license "LGPL-3.0-or-later"
  revision 3

  bottle do
    manifest_sha256 "e443feb021994d165c966ce1620d04e5bd50fd49553e7a87d913b6796a16c8e2"
    sha256 cellar: :any, arm64_golden_gate: "37c03d265f58dcaab8998b3bbe1a2694d4b8183e8f1febb40b6260cedf96932d"
    sha256 cellar: :any, arm64_tahoe:       "8ad92b04811d898994cd6e4c9dc4df4a1d3a7693bbd25fe25fe355b5382be7eb"
    sha256 cellar: :any, arm64_sequoia:     "d14c5b884bb08eb4979a26f82e928692dc53ad8e6b0b3ef29249749cbc9211f4"
    sha256               arm64_linux:       "7f59fdb7910aba99a6ca59a856f9408a936dca5344aacf5a4eb45f625c96f375"
    sha256               x86_64_linux:      "a25d416fb6016cb6a49daac939611855158dbb51e3db016d3a1b77213fc2a9b4"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :test
  depends_on "protobuf"

  deny_network_access!

  def install
    args = ["-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs"] if OS.mac?
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "resources/sample.pbf"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <osmpbf/osmpbf.h>

      int main() {
        OSMPBF::BlobHeader header;
        header.set_type("OSMHeader");
        std::cout << header.type() << std::endl;
        return 0;
      }
    CPP

    protobuf_flags = shell_output("pkgconf --cflags --libs protobuf").chomp.split
    system ENV.cxx, "-std=c++17", "test.cpp", "-o", "test", "-L#{lib}", "-losmpbf", *protobuf_flags
    assert_equal "OSMHeader", shell_output(testpath/"test").chomp
  end
end
