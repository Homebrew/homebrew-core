class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.943.tar.gz"
  sha256 "0221bfb2bdca92f19a14ca3cd0c29099c3624351294157e1568314bc5b2adc72"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "5e1208813153df4ff02496b7c73e01975da6bec7f857353daa071686f862775d"
    sha256 cellar: :any, arm64_golden_gate: "4a2787fe3d3a718f32504a5f43e981b11a90ae1b7bb46e8ddf7ce04bd75d8eaf"
    sha256 cellar: :any, arm64_tahoe:       "f2033e4aceecdb72eb0b83aa3156e990447ecaade5ab30e3d401f28d5e842753"
    sha256 cellar: :any, arm64_sequoia:     "19d67ca4bf54210e11ea197eda46f334684c3c755e180e35b0c2cc727db3036d"
    sha256 cellar: :any, arm64_linux:       "c6c0267d091cd02d79e33777f64a6d02805432489bf8b4ab4a15273dbb31a47b"
    sha256 cellar: :any, x86_64_linux:      "16df3395daac38fdd3eaadaca435e36af77feab6c5ef502060731d33551d0181"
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
