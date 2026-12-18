class Log4cxx < Formula
  desc "Library of C++ classes for flexible logging"
  homepage "https://logging.apache.org/log4cxx/index.html"
  url "https://www.apache.org/dyn/closer.lua?path=logging/log4cxx/2.0.0/apache-log4cxx-2.0.0.tar.gz"
  mirror "https://archive.apache.org/dist/logging/log4cxx/2.0.0/apache-log4cxx-2.0.0.tar.gz"
  sha256 "52bdc3cd7039b0e3ca0fe6ce6aaab1c693b47d53d2aabb2e11e83dc1e0a355e0"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4faac08e68628aa0cc0626ad3df36ec4d939e01d180ef990db18902c5571f556"
    sha256 cellar: :any, arm64_golden_gate: "780e8db006e9d776590c0955b73f66463920cddb86e5b64a956f4f5da0c1e4f8"
    sha256 cellar: :any, arm64_tahoe:       "d3705a7ab192dec9e08ffce8672be30baf9516949c12e917dd483d1f181b97d7"
    sha256 cellar: :any, arm64_sequoia:     "e31d7f2f305c7784568a3a4197aba2632639c80c03672b2be486691411f9a02e"
    sha256 cellar: :any, arm64_linux:       "8231033d2e896276ef00d4e88d47fddfd093f99241456a5412a2c2cfc236e692"
    sha256 cellar: :any, x86_64_linux:      "4a7f266e56a1a0cbb091bb714e0d9c9564beb253cc2f5b7b4006a166ce603ae8"
  end

  depends_on "cmake" => :build
  depends_on "apr"
  depends_on "apr-util"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DBUILD_SHARED_LIBS=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <log4cxx/logger.h>
      #include <log4cxx/propertyconfigurator.h>
      int main() {
        log4cxx::PropertyConfigurator::configure("log4cxx.config");

        log4cxx::LoggerPtr log = log4cxx::Logger::getLogger("Test");
        log->setLevel(log4cxx::Level::getInfo());
        LOG4CXX_ERROR(log, "Foo");

        return 1;
      }
    CPP

    (testpath/"log4cxx.config").write <<~EOS
      log4j.rootLogger=debug, stdout, R

      log4j.appender.stdout=org.apache.log4j.ConsoleAppender
      log4j.appender.stdout.layout=org.apache.log4j.PatternLayout

      # Pattern to output the caller's file name and line number.
      log4j.appender.stdout.layout.ConversionPattern=%5p [%t] (%F:%L) - %m%n

      log4j.appender.R=org.apache.log4j.RollingFileAppender
      log4j.appender.R.File=example.log

      log4j.appender.R.MaxFileSize=100KB
      # Keep one backup file
      log4j.appender.R.MaxBackupIndex=1

      log4j.appender.R.layout=org.apache.log4j.PatternLayout
      log4j.appender.R.layout.ConversionPattern=%p %t %c - %m%n
    EOS

    system ENV.cxx, "-std=c++17", "test.cpp", "-o", "test", "-L#{lib}", "-llog4cxx"
    assert_match(/ERROR.*Foo/, shell_output("./test", 1))
  end
end
