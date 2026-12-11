class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.948.tar.gz"
  sha256 "3a86a1dd3a56c47f04422eb0f21fe7f61679aea42e9b63f5a50d615ae6af1d5c"
  license "Apache-2.0"
  revision 1
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "d7b27fbccc3a393ea04287b69383a303b55ca35d0c7b1ceb466929bce970c34d"
    sha256 cellar: :any, arm64_golden_gate: "46a19c03c79985ebd1c79bbcbdeca45219eec8ed63e52be0d19d4bbddd360c49"
    sha256 cellar: :any, arm64_tahoe:       "57a0ecb3f608279e656f843e19ef4eb4de398eabf8a311b78a54eaa9864771da"
    sha256 cellar: :any, arm64_sequoia:     "e625bc8cf6161dc4546489b409c8836379960b97582f0a4db59a7266405af83c"
    sha256 cellar: :any, arm64_linux:       "fddf90be1df17dfe4d2216d7900f565f9f3b44b11c855a9420d17eb2c8a318df"
    sha256 cellar: :any, x86_64_linux:      "c893ae449b935fc6f770cc38410fef0571ece8559e1641bba2f4b68e7510ba3d"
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
