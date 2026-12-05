class AzureStorageCommonCpp < Formula
  desc "Provides common Azure Storage-related abstractions for Azure SDK"
  homepage "https://github.com/Azure/azure-sdk-for-cpp/tree/main/sdk/storage/azure-storage-common"
  url "https://github.com/Azure/azure-sdk-for-cpp/archive/refs/tags/azure-storage-common_12.15.0.tar.gz"
  sha256 "23a10c84418f6d8c07858277f3b8e7c7344008f1ab9eacabdc485fb0744903e5"
  license "MIT"
  revision 2
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^azure-storage-common[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "63041ab28de829a9f434a220fa24d557c512a4a16b81c21bc4e6cb1879bf23af"
    sha256 cellar: :any, arm64_golden_gate: "b6b0431fecaf3a382d990adee28d69e4996849ae8839c5aadca9d6e2ffd3b997"
    sha256 cellar: :any, arm64_tahoe:       "8c85ae486b41bce23a8e0ab7c4bfb1d75c5d45d655c1ce98184ab45f3e778c0a"
    sha256 cellar: :any, arm64_sequoia:     "a2f0309e2cc074329a8ed86e3cdcaca79c3e5adb099e5415231e47e83e75c002"
    sha256 cellar: :any, arm64_linux:       "a0b0e888e5ae50a1bd64403d79af6fb3e5d2d1dd3c332dd08499239a6571da73"
    sha256 cellar: :any, x86_64_linux:      "76c09a8b5876b854d256aa76df71ce3f9773ed1e82301154a328bb35f77a838f"
  end

  depends_on "cmake" => :build
  depends_on "azure-core-cpp"
  depends_on "openssl@4"

  uses_from_macos "libxml2"

  deny_network_access!

  def install
    ENV["AZURE_SDK_DISABLE_AUTO_VCPKG"] = "1"
    system "cmake", "-S", "sdk/storage/azure-storage-common", "-B", "build", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # From https://github.com/Azure/azure-sdk-for-cpp/blob/main/sdk/storage/azure-storage-common/test/ut/crypt_functions_test.cpp
    (testpath/"test.cpp").write <<~CPP
      #include <cassert>
      #include <string>
      #include <vector>
      #include <azure/storage/common/crypt.hpp>

      static std::vector<uint8_t> ComputeHash(const std::string& data) {
        const uint8_t* ptr = reinterpret_cast<const uint8_t*>(data.data());
        Azure::Storage::Crc64Hash instance;
        return instance.Final(ptr, data.length());
      }

      int main() {
        assert(Azure::Core::Convert::Base64Encode(ComputeHash("Hello Azure!")) == "DtjZpL9/o8c=");
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++14", "test.cpp", "-o", "test",
                    "-L#{lib}", "-lazure-storage-common",
                    "-L#{formula_opt_lib("azure-core-cpp")}", "-lazure-core"
    system "./test"
  end
end
