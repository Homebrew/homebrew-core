class Yazpp < Formula
  desc "C++ API for the Yaz toolkit"
  homepage "https://www.indexdata.com/resources/software/yazpp/"
  url "https://ftp.indexdata.com/pub/yazpp/yazpp-1.10.0.tar.gz"
  sha256 "0e71a202a78e921a34f458911e5856478b6976e096d672429a95fbbc3724e776"
  license "BSD-3-Clause"
  compatibility_version 1

  livecheck do
    url "https://ftp.indexdata.com/pub/yazpp/"
    regex(/href=.*?yazpp[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "4b5bd74ee2e6ef2260a88a492e9c81e1ff2b8d75707dcbcd2ba0691177a7bccd"
    sha256 cellar: :any, arm64_golden_gate: "45ccbcbb31e69bc360bb1f4c0c78d70b278cc8a60d63028008953f18329618b2"
    sha256 cellar: :any, arm64_tahoe:       "6c66d9eae4548456c8ada790055c5f2004574ca733e6d7fd9704199eb19d8f65"
    sha256 cellar: :any, arm64_sequoia:     "85d1f4a59ae743eb71028660db2c0977d04fc356c21539b401a6ba7670831799"
    sha256 cellar: :any, arm64_linux:       "c1da1666e250f06d42a3d2976b922cbefa953ba2c254dbcfb4ba5bb404406113"
    sha256 cellar: :any, x86_64_linux:      "1f5b554506da35af9258e7ca36637e0bc5b204f24654bf489a81a4a890d67593"
  end

  depends_on "pkgconf" => :build
  depends_on "yaz"

  deny_network_access!

  def install
    system "./configure", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <iostream>
      #include <yazpp/zoom.h>

      using namespace ZOOM;

      int main(int argc, char **argv){
        try
        {
          connection conn("wrong-example.xyz", 210);
        }
        catch (exception &e)
        {
          std::cout << "Exception caught";
        }
        return 0;
      }
    CPP

    system ENV.cxx, "test.cpp", "-std=c++11", "-I#{include}/src",
                    "-L#{lib}", "-lzoompp", "-o", "test"
    output = shell_output("./test")
    assert_match "Exception caught", output
  end
end
