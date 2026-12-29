class Rtp2httpd < Formula
  desc "Multicast RTP/RTSP-to-HTTP converter with web player and status dashboard"
  homepage "https://rtp2httpd.com"
  url "https://github.com/stackia/rtp2httpd/archive/refs/tags/v3.18.2.tar.gz"
  sha256 "50417dce29a8975e7f89451fb4a5336c6184745456f302f76001a6c5b8e06523"
  license "GPL-2.0-only"
  head "https://github.com/stackia/rtp2httpd.git", branch: "main"

  bottle do
    manifest_sha256 "50467c676fdd6ea1c9e36f2d1a328538a8d39f32ba62b751a6bec7774a17ea21"
    sha256 arm64_golden_gate: "bfaaa29ab3ac999742a5ccb5d9580bccc5e4a4369fb8a946d3bcef750f5adfb7"
    sha256 arm64_tahoe:       "b47ec31a6ce99b08736fc1f53266416dd291baaa7ce57e96df7dca9fe0e107a3"
    sha256 arm64_sequoia:     "1d2df1324308004d986e65637c90908b2ee390b23a7bf3e3a5ba0144bd3f6e1e"
    sha256 arm64_linux:       "68f7a3ecc842fb733b5bbb64009f5771be5eaa734c4761f657ce7fa4b53e6e6c"
    sha256 x86_64_linux:      "41007351cc64111e202bc6ecb93a2f0c9f406f13998b3c5857f4d8ecfb0a0622"
  end

  depends_on "cmake" => :build

  allow_network_access! :test

  def install
    ENV["RELEASE_VERSION"] = version.to_s

    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_INSTALL_SYSCONFDIR=#{etc}",
                    "-DENABLE_AGGRESSIVE_OPT=ON",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    (var/"run").mkpath
  end

  service do
    run [opt_bin/"rtp2httpd", "--config", etc/"rtp2httpd.conf",
         "--pid-file", var/"run/rtp2httpd.pid"]
    keep_alive true
    log_path var/"log/rtp2httpd.log"
    error_log_path var/"log/rtp2httpd.log"
  end

  test do
    port = free_port
    with_test_process(bin/"rtp2httpd", "--noconfig", "--listen", "127.0.0.1:#{port}") do
      sleep 2

      assert_match "rtp2httpd", shell_output("curl --silent http://127.0.0.1:#{port}/status")
    end
  end
end
