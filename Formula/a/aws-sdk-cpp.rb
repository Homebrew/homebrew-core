class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.947.tar.gz"
  sha256 "e1205b474d14b685cd7e2c17626a41f00a82356b7c4755192f95f884e8893ff8"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "1ac6080f167606628c51ef28f655b303067cfe8909f25b555ffd06439af6b424"
    sha256 cellar: :any, arm64_golden_gate: "8de6d0be83815ca1c779dc3014244988a20f5a7e55cac1140694e858a7b9bee6"
    sha256 cellar: :any, arm64_tahoe:       "4e97087318f62bbc647952d52ae997b8efd17c5e45fde5a3ce3aae2197e45c24"
    sha256 cellar: :any, arm64_sequoia:     "6430c2d8b2d76610085a9e32a4bd4a7e46dab72aadd4a237befb5894883ff0bb"
    sha256 cellar: :any, arm64_linux:       "f187ec050536d1732685537f24b8e3b29137a5b60267da38df27f0f3ab19403b"
    sha256 cellar: :any, x86_64_linux:      "3e5af4774d7defac8bfa8c525ef1e9cd71b83f617ed0b9f4d6f6f4154cb35a4e"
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
