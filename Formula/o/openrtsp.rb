class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.12.29.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.12.29.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.12.29.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "be952cbae8c7dc50eb31487ddccc122fb8acfc5dc5039e404f2a0bdf3495cb16"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "5956a72367c17d25101b1f8c76bfcf80eb52f990baa6817fd8480f5923611d48"
    sha256 cellar: :any, arm64_golden_gate: "331c89e2c8cb536b083ca4133b8061c0017e23ac9374c056cb691c0a41f34fdf"
    sha256 cellar: :any, arm64_tahoe:       "7062be0944e760e6e046deb5e7e536a0eadc9f161ac1e0f47e4ffdb26cfb01c3"
    sha256 cellar: :any, arm64_sequoia:     "5f4ccbe9f2f069c9c187a53119ebb4ece3768d0bb11d29d21b2c1d239db537d0"
    sha256 cellar: :any, arm64_linux:       "d91cb735aefb1773ea7846864af7017635cfba95b3bbb816b3a7f954aa687557"
    sha256 cellar: :any, x86_64_linux:      "f886d925fddce0e1e425f3162e2e42b079e811c3578028df79fd3a89a0f9f6dd"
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
