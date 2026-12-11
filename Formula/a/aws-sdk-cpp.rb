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
    manifest_sha256 "ef7a1033b68c20e326fbef2c466d286e5d41f57cc4531d63d9b8df92aa8cc5bf"
    sha256 cellar: :any, arm64_golden_gate: "2bedd17f769d49dfd4e4edebf08ae1a38ea0ba0fb9b4d84db861d166ce958f1e"
    sha256 cellar: :any, arm64_tahoe:       "b601b30fa8c22bd804c08e25d0df68891a8442367eb72a149f978edb06192c17"
    sha256 cellar: :any, arm64_sequoia:     "d2c5a7a86a4e546a794a9b8879e94c7ae9cbec0dc037f45dacbbd8cf813e0ebb"
    sha256 cellar: :any, arm64_linux:       "d5e13c0a8804bc9265ac9e0695ff8542616f617b36d355ed46b059de25704eb3"
    sha256 cellar: :any, x86_64_linux:      "75d285e9fde8791ffc14233651024d7e6527e047ae56c04b6377305ea70a80a0"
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
