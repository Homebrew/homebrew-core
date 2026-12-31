class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.960.tar.gz"
  sha256 "edb5dfde7dddc26a7ca5907bf696ae514dd17f7b944177254922b1473f6b469a"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "1872a9f2379a48d5d9acd3512450312dd46a10d3024b1a7f87883da9cbd02bff"
    sha256 cellar: :any, arm64_golden_gate: "e52187414d7517eff6ca04e178643d7d9f564dabc284493e10f76396b3de9cdc"
    sha256 cellar: :any, arm64_tahoe:       "d1dcd4ed2b3049981380729015a92661942d70540e9ff738f0756ac77fb8aab4"
    sha256 cellar: :any, arm64_sequoia:     "9fc1a855b5117f724edf9850792aa93ba41726586184fdbab03cb70c57b6f949"
    sha256 cellar: :any, arm64_linux:       "d3211a74eb22cd2eda5d459c11ab75914c72871402ec7a08917a6dd5233f7a9e"
    sha256 cellar: :any, x86_64_linux:      "6ce0d68ee58597373507e4414c0f04f66ca60ed99bb432a3f5a1a15f40cb63d0"
  end

  depends_on "cmake" => :build
  depends_on "aws-c-auth"
  depends_on "aws-c-common"
  depends_on "aws-c-event-stream"
  depends_on "aws-c-http"
  depends_on "aws-c-io"
  depends_on "aws-c-s3"
  depends_on "aws-crt-cpp"

  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # Avoid OOM failure on Github runner
    ENV.deparallelize if OS.linux? && ENV["HOMEBREW_GITHUB_ACTIONS"].present?

    linker_flags = ["-Wl,-rpath,#{rpath}"]
    # Avoid overlinking to aws-c-* indirect dependencies
    linker_flags << "-Wl,-dead_strip_dylibs" if OS.mac?

    args = %W[
      -DBUILD_DEPS=OFF
      -DCMAKE_MODULE_PATH=#{formula_opt_lib("aws-c-common")}/cmake/aws-c-common/modules
      -DCMAKE_SHARED_LINKER_FLAGS=#{linker_flags.join(" ")}
      -DENABLE_TESTING=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <aws/core/Version.h>
      #include <iostream>

      int main() {
          std::cout << Aws::Version::GetVersionString() << std::endl;
          return 0;
      }
    CPP
    system ENV.cxx, "-std=c++11", "test.cpp", "-L#{lib}", "-laws-cpp-sdk-core", "-o", "test"
    system "./test"
  end
end
