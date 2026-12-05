class AzureCoreCpp < Formula
  desc "Primitives, abstractions and helpers for Azure SDK client libraries"
  homepage "https://github.com/Azure/azure-sdk-for-cpp/tree/main/sdk/core/azure-core"
  url "https://github.com/Azure/azure-sdk-for-cpp/archive/refs/tags/azure-core_1.16.5.tar.gz"
  sha256 "058bf5652bc3d70bf0fdb996e5df5296baba60db2ff54572a46c1dbc26ec4d0c"
  license "MIT"
  compatibility_version 3

  livecheck do
    url :stable
    regex(/^azure-core[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f14cfcb7c86cf39a8903bab27c729293f7fa76589867d127fe2e11a73412dc29"
    sha256 cellar: :any, arm64_golden_gate: "2fb07d20072dc040e558b059a30beeda7bce9c1e772649631ca52c770e73ad2e"
    sha256 cellar: :any, arm64_tahoe:       "dbda9e888fc2a107f505ccccd4ce7136e40594511f30c10c65e6a8ded77825df"
    sha256 cellar: :any, arm64_sequoia:     "f1574b17baccf95c23355a7f894ed7e03c8c6b8084611d0047fcb6a2b745d0c4"
    sha256 cellar: :any, arm64_linux:       "e1d3d34e1b1fab8531f7f1c2fd6e9d23eda09cd47a5998f5bffd8bcc65974309"
    sha256 cellar: :any, x86_64_linux:      "6b6c12c49cf5896ee81d487b6a90ae079e4f16016c0086997aec33b0cd923557"
  end

  depends_on "cmake" => :build
  depends_on "openssl@4"

  uses_from_macos "curl"

  deny_network_access!

  def install
    ENV["AZURE_SDK_DISABLE_AUTO_VCPKG"] = "1"
    system "cmake", "-S", "sdk/core/azure-core", "-B", "build", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # From https://github.com/Azure/azure-sdk-for-cpp/blob/main/sdk/core/azure-core/test/ut/datetime_test.cpp
    (testpath/"test.cpp").write <<~CPP
      #include <cassert>
      #include <azure/core/datetime.hpp>

      int main() {
        auto dt1 = Azure::DateTime::Parse("20130517T00:00:00Z", Azure::DateTime::DateFormat::Rfc3339);
        auto dt2 = Azure::DateTime::Parse("Fri, 17 May 2013 00:00:00 GMT", Azure::DateTime::DateFormat::Rfc1123);
        assert(0 != dt2.time_since_epoch().count());
        assert(dt1 == dt2);
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++14", "test.cpp", "-o", "test", "-L#{lib}", "-lazure-core"
    system "./test"
  end
end
