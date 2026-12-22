class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.12.21.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.12.21.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.12.21.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "621a7c37c305e6d6e7aa6f22bbdb4ffda020060519fadaeca514c3d5bcc0a64e"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ca1d20f6941fda77d3fe16e6475fdd26c34ef005220eb22fddd64c69c4e2834b"
    sha256 cellar: :any, arm64_golden_gate: "388194daa73dcc871f155e097dd7666d60f04f3a404e038a2327bb35676600b5"
    sha256 cellar: :any, arm64_tahoe:       "c82d426fd64d7adebb247d3322016e4e3bbbc7020cdc84b3ed9b5d6341d88c9d"
    sha256 cellar: :any, arm64_sequoia:     "6fca7bc52aa7c69871d0a92a51deaf9288acbb9eb7a28b299178e9376eb0c096"
    sha256 cellar: :any, arm64_linux:       "0557864fc4fd3962d21d240026b5d245fb4caa930046a1a46017d2456f1c3f70"
    sha256 cellar: :any, x86_64_linux:      "d0f1e8363c3e16f5976a12b28dadbb451ed8854ad9d52c16a1fe4e3fc99ae9e7"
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
