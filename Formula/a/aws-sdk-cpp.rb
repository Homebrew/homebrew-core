class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.945.tar.gz"
  sha256 "31856ee91ee104831e9ead9b861d3d750660b5fc0a739a52268e3e8670f422c3"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "aea91d4207666bf8cda6468dd2a08d95c8a374ff4a5e7b53ac81129653af7d0c"
    sha256 cellar: :any, arm64_golden_gate: "1a922ec6abc88934ee8969ab54c5cf51d6743ffb2cc2bbe21162b5ec1a6da13e"
    sha256 cellar: :any, arm64_tahoe:       "478682ca6d722be3d9f33c14bb03ffe7d208647597069509849d8dcdcaff2714"
    sha256 cellar: :any, arm64_sequoia:     "3236cb52bef1e3622079625d01c916608fcfa28a852eeb0a7dac3d2cc3e28e6c"
    sha256 cellar: :any, arm64_linux:       "a602567aebe823bfa728737785f6c420ed589f753f5c16a764100d30d8f39ffd"
    sha256 cellar: :any, x86_64_linux:      "00d001efad35d25d3e7221cd5e4fbce03961b900c3db5db951df354b4bf72912"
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
