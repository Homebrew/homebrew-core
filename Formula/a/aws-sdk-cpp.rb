class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.953.tar.gz"
  sha256 "3bd159bfd9b46c7c832b9273e15a38625582ef03e2eb1ac21ecb98246cda4cdd"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "2e6309d8876a9f394bfc10d01bee98d2ce6979c4df58ce7d0ae56eca5dd8f775"
    sha256 cellar: :any, arm64_golden_gate: "9558bf5214bdf854023fb9a79da0b63b24e63b0799be478a106cd38f6b7112c9"
    sha256 cellar: :any, arm64_tahoe:       "fcc1e7bf2e3d47a6d3f05876c3b2630ebaa0843f3564c694f3efc89443b1526d"
    sha256 cellar: :any, arm64_sequoia:     "d3f67fecce74b025cd8e96a5a727e5596ce439d04d3869d51193fb46979897db"
    sha256 cellar: :any, arm64_linux:       "31d54ec173c872e6cbccd48147e6c943a18ad5fc958fd81e367128f1b9d6c9a1"
    sha256 cellar: :any, x86_64_linux:      "f9ddf2eb995fa1451e6d378da1cb8dc9d291426095f2dcddade94b392b607756"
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
