class Protobuf < Formula
  desc "Protocol buffers (Google's data interchange format)"
  homepage "https://protobuf.dev/"
  url "https://github.com/protocolbuffers/protobuf/releases/download/v37.0/protobuf-37.0.tar.gz"
  sha256 "d754516f16e6b7ebe8a7bb7584e58660732cfff9e26a06d559153d72ed52467d"
  license "BSD-3-Clause"
  compatibility_version 8

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c9868af9b28cec7aa5f8b3607c1d6f1700f816d72da76d57cabb21a99a914eea"
    sha256 cellar: :any, arm64_golden_gate: "f14884903d2bc45c9ed4597dd440450ed6a64cf5364d02125bb722522427cbad"
    sha256 cellar: :any, arm64_tahoe:       "75f6a07ed13cb59fe63caf06aeb5f6116f75ee01971ffc5ba43cab2ce04b7904"
    sha256 cellar: :any, arm64_sequoia:     "4bf61778f460509b74ef61dbe7378497cdedb28f5005a695a7687361621e6e54"
    sha256               arm64_linux:       "6c4265c80f0b25a27d05bbab066898f9f93c80a336e8ceea55f260908e61d177"
    sha256               x86_64_linux:      "d05ea70bdcf38d2631672b530fce7deb5807cd981929a073489b244bfe44af86"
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
