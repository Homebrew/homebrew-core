class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.955.tar.gz"
  sha256 "fb34336e55691665c64b5fa21ec559e397b8ddf86f5ba694fa8a78b8fe026fe5"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "59da4315c558175a0065b7bbee50956cf02ffdfcd38c6aefa2748498fc7faa58"
    sha256 cellar: :any, arm64_golden_gate: "e7f755eab82e89513a07889ed256305fcd2d3fc79e4313f3fef145823a41572d"
    sha256 cellar: :any, arm64_tahoe:       "d61985c0c3aeed3f003eb41849d1887c9d9b7f1322afaac2dd231c32a604dd13"
    sha256 cellar: :any, arm64_sequoia:     "5a2200191ea44feb02b68bca3b61941a78939b0c10ba8b53a9fc2941accd2973"
    sha256 cellar: :any, arm64_linux:       "bc14aad627cf277fed1816ec361de8576be58377887c4f0065dc05e9c9b25efa"
    sha256 cellar: :any, x86_64_linux:      "070d3517cdf27f21ae8c687109601fc87de362032c49c889e2591a2ad3c8b099"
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
