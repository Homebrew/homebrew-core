class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.949.tar.gz"
  sha256 "895d34a54c834ce01aa0593319045754c9cbf3897c3b94c0880c9b520000f581"
  license "Apache-2.0"
  revision 1
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "520cec90e1fa2bc2a1c8648f059846292767499ebf534cb5089f80d93e49a183"
    sha256 cellar: :any, arm64_golden_gate: "d861c3aeaa85d60f878a544d7fd1d9de9838472baad24ad91315b7c9aded4ea7"
    sha256 cellar: :any, arm64_tahoe:       "aed4b65a2ad682c4b0e84cc78df969ca3fcc8687f7a375bbd4e826cfede5078f"
    sha256 cellar: :any, arm64_sequoia:     "eb546486fa837666762d5e94d900a24cb1d4eef852514dc4b66615c43aff77ae"
    sha256 cellar: :any, arm64_linux:       "269f7cfcb3841dd3ec0955897ed51b5742895d9416ed011d2172327b239b321c"
    sha256 cellar: :any, x86_64_linux:      "b429f9945d445edb109fca55e6fdf2a3683220f17bf7e7b487158730ce81f2ee"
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
