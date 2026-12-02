class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.12.01.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.12.01.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.12.01.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "619226cecdcfbaedd4229e0abdff0f42d57dbccc4f860e170e8a57e184082e39"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "547b8e527f4a905e42ba1cbd747fba4adf4114e454d51f133df47b26e1467ec3"
    sha256 cellar: :any, arm64_golden_gate: "dbe011cccc7f420796e4e46add7d71dab065cb339b67954212086c3fbcec8dc5"
    sha256 cellar: :any, arm64_tahoe:       "8a3251550f56468270dc174f6fd1197b0fd74d6793ed64f4bd3aba21ca983944"
    sha256 cellar: :any, arm64_sequoia:     "ff571c1aa24027ce79e29bfdafa566090852b36b5043b58c581eeb5ba9644823"
    sha256 cellar: :any, arm64_linux:       "34580ddfaef0f92d95e1c3d778af312d07ad591295f699f2ec22411431f91077"
    sha256 cellar: :any, x86_64_linux:      "b84815148ece40478c57a92d8a3114b7a19d7d58b49bff56b2feee2a0e30533f"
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
