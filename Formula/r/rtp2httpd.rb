class Rtp2httpd < Formula
  desc "Multicast RTP/RTSP-to-HTTP converter with web player and status dashboard"
  homepage "https://rtp2httpd.com"
  url "https://github.com/stackia/rtp2httpd/archive/refs/tags/v3.19.0.tar.gz"
  sha256 "51617455a74daa6a404417c4f6b21d0c2873486e711ac76bf2db029e394a77e9"
  license "GPL-2.0-only"
  head "https://github.com/stackia/rtp2httpd.git", branch: "main"

  bottle do
    manifest_sha256 "0b3a6a59a90bc10ed2e3162622a176ddcba9a6a2d4f17a6324faba6d6099f81c"
    sha256 arm64_golden_gate: "0ae159165d5faab3c01eec209e63c81e6db7855fdc9f11f042102044a68e6b19"
    sha256 arm64_tahoe:       "bcc5ba2bc83772fb71b6a1dfd5e6b3119ff3dacd16677adb535e55eda7e50098"
    sha256 arm64_sequoia:     "a5591b4c9e7bd8c59e9f3aea5c7a1ea96cd65895e443a2b72070b31fb1df8ca0"
    sha256 arm64_linux:       "b60057dd9fcbe0e2982ead076a66c979f256bca240b623c6748d5a134839de16"
    sha256 x86_64_linux:      "2bcd38c126f6fc8a8ea2f5b3bef37f26cb15a5d2a05c3533a6018885556c748d"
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
