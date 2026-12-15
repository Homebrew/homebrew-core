class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.950.tar.gz"
  sha256 "bc6fbc954202f466ad757f600b6b721070f52cfb4745d33b42f227394cfe7e2f"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "bb158e567ee62d45e70bc16592a3ac00eee1862e7145d5cf7d54a9b5f516911e"
    sha256 cellar: :any, arm64_golden_gate: "57f6d944f28f27dabd7bd5eb3e36c249bcdb4ae1840116e781f965ea487a7792"
    sha256 cellar: :any, arm64_tahoe:       "797df5948565485148b8169e515316868f447a590654054f3bc13e5b5a218b16"
    sha256 cellar: :any, arm64_sequoia:     "0629f564c7bdc04a5dee50b0e65f295ff3b69cb84e070d351ec65fedc41cba75"
    sha256 cellar: :any, arm64_linux:       "e86b6c0851d6d05f0ced0321a5debc59d6c81a11c51e4e2eb9df5826dcd5aa51"
    sha256 cellar: :any, x86_64_linux:      "a70ff21a7f340e2fbe406ddc1372042aca0162a4415e3a4d6c33615b5498622a"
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
