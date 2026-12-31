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
    manifest_sha256 "c9f13446ab7ff8372a38340b9f53778cec09b29b75930f156f8bfdc5b26738f1"
    sha256 cellar: :any, arm64_golden_gate: "61472b93bfae94c588e39e228d08e8f0cd7f31028b5dbb34ca5a402958df31ae"
    sha256 cellar: :any, arm64_tahoe:       "ef814263152b2f9529e9a64d37b96ac4dd34f908f1b8f21e4adbc8add05b59d8"
    sha256 cellar: :any, arm64_sequoia:     "48a6141b78740d0c71bcb8d9ce7a8f4897f0bc934abf4a4a729ea3812580a9cf"
    sha256 cellar: :any, arm64_linux:       "1891e5d25876a4ce9b00c38017ee881fce770fac622c75938d3b61a746e6800a"
    sha256 cellar: :any, x86_64_linux:      "d2cd517d5e9e5957641df898e1e080aa98ed2cb99724161237f8c3d2ca3c6e5b"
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
