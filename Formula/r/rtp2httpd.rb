class Rtp2httpd < Formula
  desc "Multicast RTP/RTSP-to-HTTP converter with web player and status dashboard"
  homepage "https://rtp2httpd.com"
  url "https://github.com/stackia/rtp2httpd/archive/refs/tags/v3.18.0.tar.gz"
  sha256 "5bd715a669649d4e9324593e56f7faa8c7c3b138f3a29c9fbc2312cd00628e7d"
  license "GPL-2.0-only"
  head "https://github.com/stackia/rtp2httpd.git", branch: "main"

  bottle do
    manifest_sha256 "f8594723c21537fcca824b9c02fa24a38bf395040e92227adf39ba8ed7af43be"
    sha256 arm64_golden_gate: "38e06af0f4051bef08fbf5e9514a4c0c3d531d553c02cfa78b341b43ac8747fa"
    sha256 arm64_tahoe:       "3adb56a1f1bcb676dcd96285f5194c669f2f71dcf921d48c8c01ffeb0d77f5cd"
    sha256 arm64_sequoia:     "e47c117f4b60363159d8185fb692d23e144293e0c0c47906e79478220f752a63"
    sha256 arm64_linux:       "0643af503cd17183558ae42444d0f7f1cee6a9b691b7b55b35da514934f7efea"
    sha256 x86_64_linux:      "fb2d1d89e7d7ab872cb6a2ca772096c7439d283d508b30ea1af01596f83f27c7"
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
