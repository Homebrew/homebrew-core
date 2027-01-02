class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2027.01.01.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2027.01.01.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2027.01.01.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "066899ac559966d89289693250d417f781da509d73cf120601dd26f903b1d0f5"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "8d61e95bfc22f52e3cdb2c69c148086f32b8827dbdbb5dbdf560ff63f3a1c5e4"
    sha256 cellar: :any, arm64_golden_gate: "6c6a118dafd4fc17e0ca356f870c211f908005dbe5c76f711c6d2b8a19912b19"
    sha256 cellar: :any, arm64_tahoe:       "45297b5d9c29b761aa61c5bf66d46d8dd27a175244e56e06ea452eefd0feff33"
    sha256 cellar: :any, arm64_sequoia:     "1b0e88d474edfecd2cea8f449a1943e2cbf3e15f298f8f8804368a6a1b117705"
    sha256 cellar: :any, arm64_linux:       "bb9c8fe3952ab34f018c8a86bdda292937f8a4499066f0d4ee04c135c194c0a7"
    sha256 cellar: :any, x86_64_linux:      "626a25e570762922008744b34f688931ccdbc7935bbf38d39302b3ae171eff3e"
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
