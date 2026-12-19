class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.12.19.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.12.19.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.12.19.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "a390b3fdf02a90c5fe97f067bd04db031f64e9f314cc15501c80cfc30e86ace3"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6278ec99154ee1bb620841731c1964855f071d0a91de81a67835b3100359cf93"
    sha256 cellar: :any, arm64_golden_gate: "5e80893bbafa6bb6b1cd7825f4cbbd916342499e3ae1d3efabd78be5eb45f04d"
    sha256 cellar: :any, arm64_tahoe:       "de62389b87461690877db28944d0785b2c73a03c5ddc3d1ca9fa436daebd5ce1"
    sha256 cellar: :any, arm64_sequoia:     "c015eff91bc46fefc49a6ba76ee30ad6df2246f70ba1a0e42a678500cd55efc4"
    sha256 cellar: :any, arm64_linux:       "d3102436a9b7108e6d6d5c60776dfa15921f0b56b5d051c363668a86b52261bc"
    sha256 cellar: :any, x86_64_linux:      "11bc37fecf97639da5072e7073b872aec2930c5208433c7a2773e4c825d920b1"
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
