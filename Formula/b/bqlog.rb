class Bqlog < Formula
  desc "Cross-language logging library"
  homepage "https://github.com/Tencent/BqLog"
  url "https://github.com/Tencent/BqLog/archive/refs/tags/Release_2.8.5.tar.gz"
  sha256 "e3f615f803454b75029034f414fce71d1f3150c9f41a292a4e0fb7637a2370ef"
  license "Apache-2.0"
  head "https://github.com/Tencent/BqLog.git", branch: "main"

  livecheck do
    url :stable
    regex(/^Release[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "3ac29ce458e8f01ea0689826af2b3071c02a188a9362feed786f40c76d7b2c62"
    sha256 cellar: :any, arm64_golden_gate: "5a4cf0373868bf9c3b0ffdd89dc3b6a500c5d0e4ef22213e657930586bcdaf4d"
    sha256 cellar: :any, arm64_tahoe:       "368662cf88e23e436d3edf9e464f4d602a1c1ae21ecdf6d291deae5617036cf5"
    sha256 cellar: :any, arm64_sequoia:     "382a9ea9632f3f7cb0bc8984bc31ef80ca5bdf4e5cc95743c4a5ec52e411b6e5"
    sha256 cellar: :any, arm64_linux:       "389591cfddcf0ca6f4dd6cf26fafe4a6f67b6cb233976707eca1a7fca32eb362"
    sha256 cellar: :any, x86_64_linux:      "d7530f64559dc7d8293d3515c462146ec6edb3b0a75ccfe1470a8c7315c9d55e"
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
