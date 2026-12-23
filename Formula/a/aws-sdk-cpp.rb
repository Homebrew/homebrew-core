class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.956.tar.gz"
  sha256 "d66ed3ddc76d7a9f4848714d83bdab0d1ff0fdc783749180ec67cc8247aff81a"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "5e4a89f1ee33471842d13defd3ea2c942bb352793e8b15e45d770fbaa83706e8"
    sha256 cellar: :any, arm64_golden_gate: "6509269f720891bdf600cc1b31a2f76eda971af71084da0e346ed550ff42c6f8"
    sha256 cellar: :any, arm64_tahoe:       "1af115da05518be180b0f3cac8a19f4a7d0922ba556a3967d313c74ca26f4f35"
    sha256 cellar: :any, arm64_sequoia:     "cf96134b420d1c72c25ff6f29ac3d75bdb7f88938b4b9c8a8eedbdc121702978"
    sha256 cellar: :any, arm64_linux:       "6392e5f6f35e81e0026069d4da8594f3d5a48341b6ec008a3ccc264f3c075afc"
    sha256 cellar: :any, x86_64_linux:      "d35c4d58661bff24c16de315d8b2390e11ca2a36987977e0adac7409eeffaa34"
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
