class Bqlog < Formula
  desc "Cross-language logging library"
  homepage "https://github.com/Tencent/BqLog"
  url "https://github.com/Tencent/BqLog/archive/refs/tags/Release_2.8.6.tar.gz"
  sha256 "dd4ea3f42bb191c83d89f50ab581da455b4c8b21ca52440a59079932f620dbfb"
  license "Apache-2.0"
  head "https://github.com/Tencent/BqLog.git", branch: "main"

  livecheck do
    url :stable
    regex(/^Release[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cefbd11efd4d20896b885d7af043a60f7f05ab16670388b089dd9bec873f1d87"
    sha256 cellar: :any, arm64_golden_gate: "29b84bf10634c13b040ad3d1ecec97ed50bd152f95d055fa0e442445793bcec6"
    sha256 cellar: :any, arm64_tahoe:       "e2aace6cc32f105c975c9cc44338c1ade66111de2db01349e335aeaf1011656c"
    sha256 cellar: :any, arm64_sequoia:     "194f1bf2222039d463709c9193e59fef0a00c256dcc610a25acc9ef7bcae3b17"
    sha256 cellar: :any, arm64_linux:       "27e91404876bca43dddf7dcbee7cd10796010e8052d9f87327cc820fc7dae488"
    sha256 cellar: :any, x86_64_linux:      "19c401e02fad4d7239a75fe2224949efff62916ec498055b91fe020c2179e8ca"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = %w[-DBUILD_LIB_TYPE=both -DBQ_WERROR=OFF]
    # Build for the native architecture instead of upstream's universal default
    args << "-DCMAKE_OSX_ARCHITECTURES=#{Hardware::CPU.arch}" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Each tool installs another copy of the library's docs directory
    rm_r share.glob("doc/BqLog_*/docs")
  end

  test do
    (testpath/"test.cpp").write <<~'CPP'
      #include <bq_log/bq_log.h>

      int main() {
        bq::log log = bq::log::create_log("test",
          "appenders_config.file.type=compressed_file\n"
          "appenders_config.file.file_name=log/test\n"
          "appenders_config.file.levels=[all]");
        if (!log.is_valid()) return 1;
        log.info("Hello Homebrew!");
        log.force_flush();
        return 0;
      }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++17", "-I#{include}", "-L#{lib}", "-lBqLog", "-Wl,-rpath,#{lib}", "-o", "test"
    system "./test"

    log_file = testpath.glob("log/test_*.logcompr").first
    assert_match "Hello Homebrew!", shell_output("#{bin}/BqLog_LogDecoder #{log_file}")
  end
end
