class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.954.tar.gz"
  sha256 "5167bbc9c11aa802e0b64187dee853a19497d12c4af796f1e1010883b3131c59"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "210525e3a36710c2791abdb8b3986d8847e890076adbadc0826e2c89ed06a815"
    sha256 cellar: :any, arm64_golden_gate: "49095a6957ca900fb36d97997496e673577bd0028df96eed146faa9215aabc92"
    sha256 cellar: :any, arm64_tahoe:       "03ec14cb9b7e211cadad3583198127e46f244e23cd0d116ff93577f19cfdc560"
    sha256 cellar: :any, arm64_sequoia:     "2fcc48f6fce316bfabb833bf6abd61b2e8d6bd656b3b604ab6767524a20ca282"
    sha256 cellar: :any, arm64_linux:       "739b7f87ed87dd84aaa42f66f004a5b46233faa0de091d463dad23df72244dea"
    sha256 cellar: :any, x86_64_linux:      "bd55b5437dbfc8b39980551717ac44f122a21c88fc80082d8d8786b749cd2b2e"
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
