class AzureStorageBlobsCpp < Formula
  desc "Microsoft Azure Storage Blobs SDK for C++"
  homepage "https://github.com/Azure/azure-sdk-for-cpp/tree/main/sdk/storage/azure-storage-blobs"
  url "https://github.com/Azure/azure-sdk-for-cpp/archive/refs/tags/azure-storage-blobs_12.19.1.tar.gz"
  sha256 "2f7af311f5c21b3eaf797d3184b50ac741652e534b3b3d0346a4bb88427c6d06"
  license "MIT"
  revision 1

  livecheck do
    url :stable
    regex(/^azure-storage-blobs[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e0b872f412a76e6f066461d5c4fc252511d914f4ddaf484697433676fe17bfb0"
    sha256 cellar: :any, arm64_golden_gate: "0fabcc228a842632f21264871ddba432a283d28fcf074d5ce70fbce85dd935f7"
    sha256 cellar: :any, arm64_tahoe:       "a7ad6489caf8ee88209c8e47bd71788443f9e5b0cd146753d90f216df1053a13"
    sha256 cellar: :any, arm64_sequoia:     "c0e0c58a8def77f6123c181db33b64501636be7fbd44d31bf5cd846cda7019ce"
    sha256 cellar: :any, arm64_linux:       "d9d85c1f7bfeaee87293c3c66b4fd3616f7a5e3d22c91865f0d64960ac9b6de9"
    sha256 cellar: :any, x86_64_linux:      "f60bd9db55003d748b3a03b7372cfb1f35ba6dd404f1398700c302e1a06318d4"
  end

  depends_on "cmake" => :build
  depends_on "azure-core-cpp"
  depends_on "azure-storage-common-cpp"
  depends_on "flatcc"
  depends_on "nanoarrow"

  deny_network_access!

  def install
    ENV["AZURE_SDK_DISABLE_AUTO_VCPKG"] = "1"
    # TODO: Remove when upstream supports shared flatcc: https://github.com/Azure/azure-sdk-for-cpp/issues/7437
    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DFLATCCRT_LIB_PATH_RELEASE=#{formula_opt_lib("flatcc")}/#{shared_library("libflatccrt")}
    ]
    system "cmake", "-S", "sdk/storage/azure-storage-blobs", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    # From https://github.com/Azure/azure-sdk-for-cpp/blob/main/sdk/storage/azure-storage-blobs/test/ut/simplified_header_test.cpp
    (testpath/"test.cpp").write <<~CPP
      #include <azure/storage/blobs.hpp>

      int main() {
        Azure::Storage::Blobs::BlobServiceClient serviceClient("https://account.blob.core.windows.net");
        Azure::Storage::Blobs::BlobContainerClient containerClient(
            "https://account.blob.core.windows.net/container");
        Azure::Storage::Blobs::BlobClient blobClinet(
            "https://account.blob.core.windows.net/container/blob");
        Azure::Storage::Blobs::BlockBlobClient blockBlobClinet(
            "https://account.blob.core.windows.net/container/blob");
        Azure::Storage::Blobs::PageBlobClient pageBlobClinet(
            "https://account.blob.core.windows.net/container/blob");
        Azure::Storage::Blobs::AppendBlobClient appendBlobClinet(
            "https://account.blob.core.windows.net/container/blob");
        Azure::Storage::Blobs::BlobLeaseClient leaseClient(
            containerClient, Azure::Storage::Blobs::BlobLeaseClient::CreateUniqueLeaseId());

        Azure::Storage::Sas::BlobSasBuilder sasBuilder;

        Azure::Storage::StorageSharedKeyCredential keyCredential("account", "key");
        return 0;
      }
    CPP
    system ENV.cxx, "-std=c++14", "test.cpp", "-o", "test",
                    "-L#{lib}", "-lazure-storage-blobs",
                    "-L#{formula_opt_lib("azure-core-cpp")}", "-lazure-core"
    system "./test"
  end
end
