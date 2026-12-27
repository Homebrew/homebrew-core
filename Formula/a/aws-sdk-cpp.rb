class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.957.tar.gz"
  sha256 "4a23dad4f36572c049d9ade44c26f58e137df01a005f7f4ec93fa0a7c504627c"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "56eeb835af5d6d7e329bdcc015d34a1ceea74d3c0904f4efdb628cfb7a6fcf47"
    sha256 cellar: :any, arm64_golden_gate: "dae6d1d0ecac09db58c0c0a60bddf2de522d2db8699d1420c6c3452355237876"
    sha256 cellar: :any, arm64_tahoe:       "b1594324f0bb9e5bcfdd072eebea256a0df48d5cf0d942811c7c7b87ec2b9000"
    sha256 cellar: :any, arm64_sequoia:     "8a2522afecc2e6f34b5e1b0ad43bdde1af2615519892218de391629b6ec738ca"
    sha256 cellar: :any, arm64_linux:       "1658f4a296b89f4281048a0d35ee14c44700d89d1f274af261a381b8407ed71a"
    sha256 cellar: :any, x86_64_linux:      "b9b09f72bc53da0c69860b2b118c35e38df7c33ca869eede54e65052055d0ca7"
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
