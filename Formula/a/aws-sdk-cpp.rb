class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.942.tar.gz"
  sha256 "1225e81bcd120948a125900ad117042bbc6d3dd0a725fa1a9fe8e793c96616bc"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "4ac8bd1df560760cc2b1bb04e2041bccc926d9f1622585fad7ae67ed105578e5"
    sha256 cellar: :any, arm64_golden_gate: "f8ba311e0c57e93756575ec244b3e01ed9a4cdc0ee7b464bc7ec9a49fd3ba770"
    sha256 cellar: :any, arm64_tahoe:       "72f80ab64878c6f4cfbe3ed14999a115392e08ecd5f13aaa17ee41d8e0284107"
    sha256 cellar: :any, arm64_sequoia:     "29d806496d6d88b24659a363626f6102a1aac76d8866f67fa11e9e68402a9925"
    sha256 cellar: :any, arm64_linux:       "5820977efc4d74533885ae2b986fbc31f79c2b7f594959dbc61cdd91803e802b"
    sha256 cellar: :any, x86_64_linux:      "98fb13a1f949e1dc2a42098f58d27d3e9d8ca36ee7334ac6f557e22422517f32"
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
