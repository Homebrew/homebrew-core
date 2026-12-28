class Rtp2httpd < Formula
  desc "Multicast RTP/RTSP-to-HTTP converter with web player and status dashboard"
  homepage "https://rtp2httpd.com"
  url "https://github.com/stackia/rtp2httpd/archive/refs/tags/v3.18.1.tar.gz"
  sha256 "2902c9409dec7c547f2b4f6d384ad3f91fb8eef559306d63a21fd7e63f560d87"
  license "GPL-2.0-only"
  head "https://github.com/stackia/rtp2httpd.git", branch: "main"

  bottle do
    manifest_sha256 "7010a329a347eca3b9c8e8ba205c956e3d372f215f01bb6cfc8c0030b8b6a04f"
    sha256 arm64_golden_gate: "b50178e6d55b4d96dd1fc150502e126782e3bbaafa8c42100cc8ca262e3a2cc0"
    sha256 arm64_tahoe:       "1342d424962b74c8fcaa91199ee1cf7a66c569a93fee2cd0a2e39d9a7645fe1c"
    sha256 arm64_sequoia:     "aafa80d8a0d2efa11ea3129d04adcc981f841895fd3e7832fd480404c06e25d7"
    sha256 arm64_linux:       "616536985563bbe3792f34f09871480a02cf8c89ded3a239c58882c8806c41ca"
    sha256 x86_64_linux:      "1c19f5a82eceb24fec8644a26e21d8d6c764c1d0241e8e51a53ee3b48ad3ebc9"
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
