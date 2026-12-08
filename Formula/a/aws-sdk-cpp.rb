class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.946.tar.gz"
  sha256 "50800b1cf8672ff408d0b88b9a88770b45d31b1eabc3e10614813528537b603d"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "414b34e35e5c8c91089ad692761b5f5240ce907ce84eeb0db552c65899b939c1"
    sha256 cellar: :any, arm64_golden_gate: "22731efb6850ff2ac3eb4b532589e7927491039396d27f16df167d37f7f94cbf"
    sha256 cellar: :any, arm64_tahoe:       "22f6c87996607f6daec1666ffeeab59c2c0bf634439347f640b7dc55a3e52967"
    sha256 cellar: :any, arm64_sequoia:     "cdcbca7e7dd3661d8a76afb8fe9daf615eeaeed0df59e5e22783f7a895ed0788"
    sha256 cellar: :any, arm64_linux:       "8d62c061f243eeb3064c1a9afd2ad4f11dd74f2cf3afec72ce83886aeba9a8b9"
    sha256 cellar: :any, x86_64_linux:      "0effcd34b9648d0f0e6c91f3a9b908d68562120a3a38324889ef85aa41e7ac3f"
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
