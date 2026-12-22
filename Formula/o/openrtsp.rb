class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.12.22.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.12.22.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.12.22.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "a1c1f35f895340ca488be8af8cb86489ad85a175ec243bdd8295f8069e85ec00"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "9dfc3fb5d6648fd4a40e4e2c213dd61f781c6876c99f5b8e6298023424bc7676"
    sha256 cellar: :any, arm64_golden_gate: "35652fe65ac9f3346c816342c87ff76e39705d7b43f16b54a873cd9cf09e6059"
    sha256 cellar: :any, arm64_tahoe:       "5dd19503656a0647c84006963ca3e6c40a430933e6c6d6b91ad36bd21d9e4988"
    sha256 cellar: :any, arm64_sequoia:     "6a7b389a5d685870bf99e97647b0ffaafa6be8f1142e2ef5ab182a169cfc22ba"
    sha256 cellar: :any, arm64_linux:       "2f1bfbeec9d5cc0028db71ad623e73c9a14243d8f52787281b76449a71e9fc8e"
    sha256 cellar: :any, x86_64_linux:      "13ffb507779f27fdee0da5570120dbb89bfedc3bc3f545bd5fa983d2d8161744"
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
