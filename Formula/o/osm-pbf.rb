class OsmPbf < Formula
  desc "Tools related to PBF (an alternative to XML format)"
  homepage "https://wiki.openstreetmap.org/wiki/PBF_Format"
  url "https://github.com/openstreetmap/OSM-binary/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "18ec63e28a42073db62e8fb59134b8bd410c29e8eb1d8ec1759efc9501fbf41a"
  license "LGPL-3.0-or-later"
  revision 4

  bottle do
    manifest_sha256 "a526d5214bc0ff2df2fc9a93484df7da038cc13f9fca7c30a230b9698af59c25"
    sha256 cellar: :any, arm64_golden_gate: "2db0c64d19d25cf210713767a75e21e39e048f27eb24c28bdd778d6068299dd2"
    sha256 cellar: :any, arm64_tahoe:       "e14adac6172c2f93ae02a9d8d9343ee52ef475caa303d485169f7b051a4e1acf"
    sha256 cellar: :any, arm64_sequoia:     "784f22f0824fb65666436074ca5becd553d009b6a2975015ea4100d21e4ca22a"
    sha256               arm64_linux:       "a759d14cbd048d194779811256072d9858f42df4aab744b319c330852bcc577c"
    sha256               x86_64_linux:      "8813ee772d376e3ebaecdd3b428f4652424354dca06498d53caf26e81e0838f4"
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
