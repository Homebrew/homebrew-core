class Liblerc < Formula
  desc "Esri LERC library (Limited Error Raster Compression)"
  homepage "https://github.com/Esri/lerc"
  url "https://github.com/Esri/lerc/archive/refs/tags/v4.3.1.tar.gz"
  sha256 "38daedd29f8ad4648fe7176a5a0a846b6b9472d26ada08c626dde899cece0806"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "7e56356b95060d4dfc53c52268c4f1211a514408caf3163bd8414fff6c3a6caa"
    sha256 cellar: :any, arm64_golden_gate: "a9d9127b6878770e0142a713bfeebf58b7aa07f8eaabb1a98259454dedfefa4d"
    sha256 cellar: :any, arm64_tahoe:       "2ed389212ab061acd501e8fcf6a056578c705a3a8a2b874a1c2718d5d540bcfd"
    sha256 cellar: :any, arm64_sequoia:     "88f967270be38ffd5d04c36f76066d7cabf81fd694c94131b1886192d45b334f"
    sha256 cellar: :any, arm64_linux:       "74fe3ee059223e3a0243e6f6e4976ed90bb7a869eddf633a11e7225b2b1ddd30"
    sha256 cellar: :any, x86_64_linux:      "7f51fa8e9e05cbc57da83e3aae71e0a5699104afa9e43ac76b755e0d8f0bf4ca"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cc").write <<~CPP
      #include <Lerc_c_api.h>
      #include <Lerc_types.h>
      int main() {
        const int infoArrSize = (int)LercNS::InfoArrOrder::_last;
        const int dataRangeArrSize = (int)LercNS::DataRangeArrOrder::_last;
        lerc_status hr(0);

        return 0 ;
      }
    CPP

    system ENV.cxx, "test.cc", "-std=gnu++17",
                    "-I#{include}",
                    "-L#{lib}",
                    "-lLerc",
                    "-o", "test_liblerc"

    assert_empty shell_output("./test_liblerc")
  end
end
