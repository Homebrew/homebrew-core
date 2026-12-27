class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.12.27.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.12.27.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.12.27.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "60e929e4d4f4309e35fdf41718e3e879349fbd8dc6bf69c2b478662742cba654"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "72583cd6ee8a81c21e95b1e628704b7a1b3e71add0f2a92930eb7d16ec1a3108"
    sha256 cellar: :any, arm64_golden_gate: "c598a54817b4a82df7f47ad72a10c92b028bf3a8bfb0aa783b4a0c0a2a025186"
    sha256 cellar: :any, arm64_tahoe:       "74e7037ff67c23f6fd51a60893f17a76157fa2d6bfde3d12ff7cca7e053ea2a6"
    sha256 cellar: :any, arm64_sequoia:     "c8c95b09cc058bb5402b8356fba268c0a81f9b4d6ef02c545c82d0b563dad5ac"
    sha256 cellar: :any, arm64_linux:       "b1fdb9a8e7e3d3138c213f811b0739125fad421f29efec561eb8ac9b90542a53"
    sha256 cellar: :any, x86_64_linux:      "a564a2f54076d15301deab273577cb907d92f433031e9a89486c2a1ef590c6ad"
  end

  depends_on "openssl@4"

  deny_network_access!

  def install
    # "test" was added to std::atomic_flag in C++20
    # See https://github.com/rgaufman/live555/issues/45
    ENV.append "CXXFLAGS", "-std=c++20"

    # Avoid linkage to system OpenSSL
    libs = [
      dep("openssl").opt_lib/shared_library("libcrypto"),
      dep("openssl").opt_lib/shared_library("libssl"),
    ]

    os_flag = OS.mac? ? "macosx-bigsur" : "linux"
    system "./genMakefiles", os_flag
    system "make", "PREFIX=#{prefix}",
           "LIBS_FOR_CONSOLE_APPLICATION=#{libs.join(" ")}", "install"

    # Move the testing executables out of the main PATH
    libexec.install Dir.glob(bin/"test*")
  end

  def caveats
    <<~EOS
      Testing executables have been placed in:
        #{libexec}
    EOS
  end

  test do
    assert_match "GNU", shell_output("#{bin}/live555ProxyServer 2>&1", 1)
  end
end
