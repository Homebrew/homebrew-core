class AwsSdkCpp < Formula
  desc "AWS SDK for C++"
  homepage "https://github.com/aws/aws-sdk-cpp"
  url "https://github.com/aws/aws-sdk-cpp/archive/refs/tags/1.11.944.tar.gz"
  sha256 "4b4b83d82f9dc0ee450fe964d4c362971700fa5b09319c1027b660a3c0357a0c"
  license "Apache-2.0"
  compatibility_version 3
  head "https://github.com/aws/aws-sdk-cpp.git", branch: "main"

  livecheck do
    throttle days: 1
  end

  bottle do
    manifest_sha256 "fa79a354daf303bc59a7ffbb0da419f6dcca9a9a6b2ac649137e5a52c0222ab5"
    sha256 cellar: :any, arm64_golden_gate: "655034a955102df017d3903ba907d8c79fab9a97bd67ca792f0b9cf4a6988d80"
    sha256 cellar: :any, arm64_tahoe:       "fb5bb575158555dedf9c30e81f0b067dc9f96d8aca6233f1368fd4983d63517b"
    sha256 cellar: :any, arm64_sequoia:     "44ccecc70d2cdba7743df43f543712b03c49bcb5d922c4e09b1bdab3bbe72780"
    sha256 cellar: :any, arm64_linux:       "2da27766ee67e96a768099cebf91b985eabfc26effb459651eece531a74259af"
    sha256 cellar: :any, x86_64_linux:      "7dcafdbe7d53ae913deea6970a509de89aa267c89776daa199ba6c59ed1370ca"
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
