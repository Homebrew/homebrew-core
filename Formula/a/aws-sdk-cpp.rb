class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.940.tar.gz"
  sha256 "665ef578bb577aaf2ca7ed8cee0c7544dd1b09df9ab5ffcff29e39f081b21c84"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "34a578f778a9cd94d8d7869b328f200cc0a6f74ff5106f9a14bce45cf749488b"
    sha256 cellar: :any, arm64_golden_gate: "7838f27e3160b5eab21d3a17f42178fea79071d9c0d1d4108d5e37eaaea6b614"
    sha256 cellar: :any, arm64_tahoe:       "488d246d648e39ba49fd28db90caff060b7ad03fd287de5d33b7b1ab801f4edf"
    sha256 cellar: :any, arm64_sequoia:     "47f738d47031b0a4201166cecea7aa28a913411b597d3c92cb770fdcb7ec8c97"
    sha256 cellar: :any, arm64_linux:       "adc71d3a4c6495542f34150a17cdd1a49dd4495ef43a5963150f1f50779eec6f"
    sha256 cellar: :any, x86_64_linux:      "b94d41bb573400c03b401c9de1b2112627a85c39d2588cc20e5ff58dff3754f4"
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
