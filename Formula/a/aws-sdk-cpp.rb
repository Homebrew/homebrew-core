class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.952.tar.gz"
  sha256 "e1fadb6610805a0980074c91535de442691224af3ee724331357aedf6c46bbc6"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "43a2b928e8eee2686639f56c7f991bc6b3b6a20f0e9348d408c4c4008be36237"
    sha256 cellar: :any, arm64_golden_gate: "c5db1f57bf53b775f85acbec8a4371cdee59be9c08aa1828a063e171c9f1301a"
    sha256 cellar: :any, arm64_tahoe:       "0c36efe1fa02874f6770bf3ab1608b9b481c063c0d9a3b2f49b37e89e3bdf37c"
    sha256 cellar: :any, arm64_sequoia:     "d587d713586ea1b286ce4e49cc6cf0f9d1825cbb356190b5aaaedd4a827b8459"
    sha256 cellar: :any, arm64_linux:       "c6c75e19f45d7a00a2490f2966f4e9bfd26813f3fafe46c328aa8073c1995dfc"
    sha256 cellar: :any, x86_64_linux:      "ed45c29f33226f0dcdafb954cc75a4645d45ae6dcec46a7026ba587bfb1215a2"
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
