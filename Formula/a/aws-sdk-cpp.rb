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
    manifest_sha256 "f4e5622c2a060c9d6baacefaa33eb8baa5b741802964cee9bac0cf04b7e8a3a0"
    sha256 cellar: :any, arm64_golden_gate: "5e64cf6e896e207d8b39817bde23b022b54d5afd16b0c610f45a98ee400b478d"
    sha256 cellar: :any, arm64_tahoe:       "6c33d2cdc4ee7401d6a97f6b0de4aaf56f99b45196cdb37cee4004ccb2d3ab89"
    sha256 cellar: :any, arm64_sequoia:     "92fa203ec7609a5a983746db7ae0ac37c6d6c9bca4348b505791dec3335f412d"
    sha256 cellar: :any, arm64_linux:       "3e6aad1bca9f3d89390517bf78dbb2999f7bfd9f62597e1b6fa9af847d54513f"
    sha256 cellar: :any, x86_64_linux:      "2a45c6ae7ce84653c94cdd3ddc064f8bd38de854045c8caa1d7cfd3b234b5956"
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
