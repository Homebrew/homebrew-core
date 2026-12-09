class Libmsquic < Formula
  desc "Cross-platform, C implementation of the IETF QUIC protocol"
  homepage "https://github.com/microsoft/msquic"
  url "https://github.com/microsoft/msquic/archive/refs/tags/v2.6.5.tar.gz"
  sha256 "9ebc4eeca8556cf2a4ea45584abaf6db4b776bb57572ed975cb7065e2f3635e3"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "28061a7e99fad3a961e110b28fac803b070a5d0b5ecc8dcdb8a717cd62cf4227"
    sha256 cellar: :any, arm64_golden_gate: "e51d3649b63f86294dcb2a13e75aed388fb91ba723de76a69bf3134a8665ab84"
    sha256 cellar: :any, arm64_tahoe:       "2f67f565b3de3380b9770cb9f573e1eccc17e3ab580d3166e357e11a7b31ef92"
    sha256 cellar: :any, arm64_sequoia:     "cb8e95a3f6f045f803ead4946180b458fb8fbf49156c87696f62c1db1747ec71"
    sha256 cellar: :any, arm64_linux:       "852fda7bab0d6b008916edfa448beb4d3d5bb24111295e69378d07c8ecfe8390"
    sha256 cellar: :any, x86_64_linux:      "3f7e2e434d8ba30984ea8fd16a167e049975948a61499b79b5eba12d0cf9eedf"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"

  deny_network_access!

  def install
    args = %w[
      -DQUIC_BUILD_PERF=OFF
      -DQUIC_BUILD_TOOLS=OFF
      -DQUIC_TLS_LIB=openssl
      -DQUIC_USE_EXTERNAL_OPENSSL=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    example = testpath/"example.cpp"
    example.write <<~CPP
      #include <iostream>
      #include <msquic.h>

      int main()
      {
          const QUIC_API_TABLE * ptr = {nullptr};
          if (auto status = MsQuicOpen2(&ptr); QUIC_FAILED(status))
          {
              std::cout << "MsQuicOpen2 failed: " << status << std::endl;
              return 1;
          }

          std::cout << "MsQuicOpen2 succeeded";
          MsQuicClose(ptr);
          return 0;
      }
    CPP
    system ENV.cxx, "-std=c++17", example, "-I#{include}", "-L#{lib}", "-lmsquic", "-o", "test"
    assert_equal "MsQuicOpen2 succeeded", shell_output("./test").strip
  end
end
