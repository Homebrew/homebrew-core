class Protobuf < Formula
  desc "Protocol buffers (Google's data interchange format)"
  homepage "https://protobuf.dev/"
  url "https://github.com/protocolbuffers/protobuf/releases/download/v37.1/protobuf-37.1.tar.gz"
  sha256 "860ce50b453364b758cec7edd13d9adbb999e00eca5a535bc5bbe5c0d2e7cb61"
  license "BSD-3-Clause"
  compatibility_version 9

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4785babe71494865600a12f3e6059330872db68cf4b5234438023da7ac79e768"
    sha256 cellar: :any, arm64_golden_gate: "75c14aa482eab830d447570875c313d4677b14a464d9bc6f4802e7d49100c82b"
    sha256 cellar: :any, arm64_tahoe:       "406d6fc1e7c6ab7352af24187abf5e18fa3173bc1c7d671d90f8fa11a8be87f4"
    sha256 cellar: :any, arm64_sequoia:     "0147e50c7ac70e259acc6dd342c5c8009651dda3ca7786d49bad24bb7da9ef1a"
    sha256               arm64_linux:       "38500372e0daa2e31afa2c7d19c32c820d6ba0ae41ecac520fc4ad34605fd299"
    sha256               x86_64_linux:      "ac12007260fc2c9dc586fecb85438ac6cd96ddf799cdeb0c7eb0fd7f3d6c3ee3"
  end

  depends_on "cmake" => :build
  depends_on "abseil"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  fails_with :gcc do
    version "12"
    cause "fails handling ABSL_ATTRIBUTE_WARN_UNUSED"
  end

  deny_network_access!

  def install
    # Keep `CMAKE_CXX_STANDARD` in sync with the same variable in `abseil.rb`.
    abseil_cxx_standard = 17
    cmake_args = %W[
      -DCMAKE_CXX_STANDARD=#{abseil_cxx_standard}
      -DBUILD_SHARED_LIBS=ON
      -Dprotobuf_BUILD_LIBPROTOC=ON
      -Dprotobuf_BUILD_SHARED_LIBS=ON
      -Dprotobuf_INSTALL_EXAMPLES=ON
      -Dprotobuf_BUILD_TESTS=OFF
      -Dprotobuf_FORCE_FETCH_DEPENDENCIES=OFF
      -Dprotobuf_LOCAL_DEPENDENCIES_ONLY=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *cmake_args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (share/"vim/vimfiles/syntax").install "editors/proto.vim"
    elisp.install "editors/protobuf-mode.el"
  end

  test do
    (testpath/"test.proto").write <<~PROTO
      syntax = "proto3";
      package test;
      message TestCase {
        string name = 4;
      }
      message Test {
        repeated TestCase case = 1;
      }
    PROTO
    system bin/"protoc", "test.proto", "--cpp_out=."
  end
end
