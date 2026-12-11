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
    manifest_sha256 "e35380bb9a663cba053b1b0e5acb6ceb2d043ec723ff406e67275fc89c23642e"
    sha256 cellar: :any, arm64_golden_gate: "89abdb4ccac01ae92f8bd506b81a2d98d3a4234a902aa3c4e5b0420e1322f788"
    sha256 cellar: :any, arm64_tahoe:       "a350f680bba9d91499b695810baa16797378a5e5442bd30d40970448faba9ca1"
    sha256 cellar: :any, arm64_sequoia:     "0ab9a03a09bb1844a3e30bb8d718c71110fb917a384b73c4c47b0df47427bdef"
    sha256 cellar: :any, arm64_linux:       "2639d11ec4a7b223f44feb669170ac334f47a35cf08cf4179b37abf17a7b8d59"
    sha256 cellar: :any, x86_64_linux:      "5bdddd5131a4518eac7a0bcd270b51a2c4957b19800ba5c3e61c05f78ad13074"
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
