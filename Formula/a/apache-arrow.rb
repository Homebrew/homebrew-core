class ApacheArrow < Formula
  desc "Columnar in-memory analytics layer designed to accelerate big data"
  homepage "https://arrow.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz"
  mirror "https://archive.apache.org/dist/arrow/arrow-27.0.0/apache-arrow-27.0.0.tar.gz"
  sha256 "ba2fa116c48f99f16566729bdf9f97da38b639916ba1c6988abbb51915f4f33e"
  license "Apache-2.0"
  revision 1
  compatibility_version 5
  head "https://github.com/apache/arrow.git", branch: "main"

  bottle do
    manifest_sha256 "4d16ffe98a65f84e6567c532ae53308eabc8b8ac044c43661e2e5af23d5719cb"
    sha256 cellar: :any, arm64_golden_gate: "383cb08a000474a7212a14d0eae192534e4f5a63a59ccb95ebcf9bb71fce13f7"
    sha256 cellar: :any, arm64_tahoe:       "4e6d5379a2f72b14764e40b01c23fb9b51206a892f07fe09c8be1d70b7345f4c"
    sha256 cellar: :any, arm64_sequoia:     "f076e7212d428a6ebd2802997e1daeda4f06a6d89028d92d580fc57a757f76e4"
    sha256               arm64_linux:       "02b2ee49eb14bb9112d181f574806f8414e4d6cb6ac11150468652d483ea74ac"
    sha256               x86_64_linux:      "76c703fdf37e86a0c47ca783b5e1bcea39173602d106bc6c1a7a12d6f2b623f6"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "gflags" => :build
  depends_on "rapidjson" => :build
  depends_on "xsimd" => :build
  depends_on "abseil"
  depends_on "aws-crt-cpp"
  depends_on "aws-sdk-cpp"
  depends_on "brotli"
  depends_on "grpc"
  depends_on "llvm"
  depends_on "lz4"
  depends_on "openssl@4"
  depends_on "protobuf"
  depends_on "re2"
  depends_on "simdjson"
  depends_on "snappy"
  depends_on "thrift"
  depends_on "uriparser"
  depends_on "utf8proc"
  depends_on "zstd"

  uses_from_macos "python" => :build
  uses_from_macos "bzip2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  fails_with :gcc do
    version "12"
    cause "fails handling PROTOBUF_FUTURE_ADD_EARLY_WARN_UNUSED"
  end

  resource "mimalloc" do
    url "https://github.com/microsoft/mimalloc/archive/refs/tags/v3.4.1.tar.gz"
    sha256 "37107a52c16baa80c5f74861dddda7b27bb9949e41a6637691867a94c88ca446"

    livecheck do
      url "https://raw.githubusercontent.com/apache/arrow/refs/tags/apache-arrow-#{LATEST_VERSION}/cpp/thirdparty/versions.txt"
      regex(/^ARROW_MIMALLOC_BUILD_VERSION=v?(\d+(?:\.\d+)+)$/i)
    end
  end

  deny_network_access!

  def install
    ENV.runtime_cpu_detection

    resource("mimalloc").stage("mimalloc")
    ENV["ARROW_MIMALLOC_URL"] = buildpath/"mimalloc"

    args = %W[
      -DCMAKE_INSTALL_RPATH=#{rpath}
      -DLLVM_ROOT=#{formula_opt_prefix("llvm")}
      -DARROW_DEPENDENCY_SOURCE=SYSTEM
      -DARROW_ACERO=ON
      -DARROW_COMPUTE=ON
      -DARROW_CSV=ON
      -DARROW_DATASET=ON
      -DARROW_FILESYSTEM=ON
      -DARROW_FLIGHT=ON
      -DARROW_FLIGHT_SQL=ON
      -DARROW_GANDIVA=ON
      -DARROW_HDFS=ON
      -DARROW_JSON=ON
      -DARROW_ORC=OFF
      -DARROW_PARQUET=ON
      -DARROW_PROTOBUF_USE_SHARED=ON
      -DARROW_S3=ON
      -DARROW_WITH_BZ2=ON
      -DARROW_WITH_ZLIB=ON
      -DARROW_WITH_ZSTD=ON
      -DARROW_WITH_LZ4=ON
      -DARROW_WITH_SNAPPY=ON
      -DARROW_WITH_BROTLI=ON
      -DARROW_WITH_UTF8PROC=ON
      -DARROW_INSTALL_NAME_RPATH=OFF
      -DPARQUET_BUILD_EXECUTABLES=ON
    ]
    args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac? # Reduce overlinking

    # ARROW_SIMD_LEVEL sets the minimum required SIMD. Since this defaults to
    # SSE4.2 on x86_64, we need to reduce level to match oldest supported CPU.
    # Ref: https://arrow.apache.org/docs/cpp/env_vars.html#envvar-ARROW_USER_SIMD_LEVEL
    #
    # NOTE: Do not remove this while Core 2 is oldest supported CPU
    args << "-DARROW_SIMD_LEVEL=NONE" if Hardware::CPU.intel?

    system "cmake", "-S", "cpp", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include "arrow/api.h"
      int main(void) {
        arrow::int64();
        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++20", "-I#{include}", "-L#{lib}", "-larrow", "-o", "test"
    system "./test"
  end
end
