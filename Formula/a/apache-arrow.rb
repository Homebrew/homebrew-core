class ApacheArrow < Formula
  desc "Columnar in-memory analytics layer designed to accelerate big data"
  homepage "https://arrow.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=arrow/arrow-26.0.1/apache-arrow-26.0.1.tar.gz"
  mirror "https://archive.apache.org/dist/arrow/arrow-26.0.1/apache-arrow-26.0.1.tar.gz"
  sha256 "1dd1b6701d9de58a4ed82b107539682f46ef6b9e22747e18e03204125c05a987"
  license "Apache-2.0"
  revision 5
  compatibility_version 4
  head "https://github.com/apache/arrow.git", branch: "main"

  bottle do
    manifest_sha256 "3bdeedfb6f4a5cb2169b6a59691378aff5465014cf2d9d22287a5f1a553642ad"
    sha256 cellar: :any, arm64_golden_gate: "666cbd59b57af7aa31abfc47b7d195003f64b2789b709600866cc61118a3a4d1"
    sha256 cellar: :any, arm64_tahoe:       "0173b3e2f0072db5cfbde5f6a76ec81d67ffa17a4fb5457d276c3bff8dcf3840"
    sha256 cellar: :any, arm64_sequoia:     "876c2539a307ea0a2db56fd4e029bde7e7db8516fb516fd0f3edca3e3a79220f"
    sha256               arm64_linux:       "ee204d4c67a83fbe7550374be77d3f9518d7dc5d90fd60d1cec5d5fa2205101e"
    sha256               x86_64_linux:      "db8a5dd78b27ea771aca85b3297ea20cbba0eafaf203033ebbc67be309d91a76"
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
