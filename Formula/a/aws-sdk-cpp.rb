class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.958.tar.gz"
  sha256 "b6d19845c8ac6f6c86937ff10687bfb5126026dc3cc17c78456cb6fb2abe894e"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "63ed8a32a20a5256fec0aa839887335d612077612c6c93c235cf430b483ea930"
    sha256 cellar: :any, arm64_golden_gate: "d6c8a400ddcaa9db341419f5d72011ecde2a2a5255accfa18a6783d5f153dff1"
    sha256 cellar: :any, arm64_tahoe:       "45a788ca8354e43e06f2938aeaf1657af40e59d706806ee8eea6b9dac31b47a3"
    sha256 cellar: :any, arm64_sequoia:     "feec05cac3b223d47047b3eb93b5634991540a7913ad3d3373b78d0c79404018"
    sha256 cellar: :any, arm64_linux:       "c6f173d3a5c8066f1a6cc3009051232219655634d782f5c3b388455bde5bb50e"
    sha256 cellar: :any, x86_64_linux:      "02b008dd7ee466a2fbafb87b6b1359ed1dc7c89341a690c76689c7f267bb9b8c"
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
