class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.11.29.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.11.29.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.11.29.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "0f9472708e3279d0ae618186859fba5bca3167d38e360771bc7af0067ef41a3c"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "efca143cbac2d19a1664b55cdee0c624a2a948edd16a5a26d264b50b033f65b6"
    sha256 cellar: :any, arm64_golden_gate: "42ef3cd737bb2176a62ad3b37755eb0957fc35b9984f40707cd93ebcdb59150f"
    sha256 cellar: :any, arm64_tahoe:       "974d7f9ff8fc918df1b84069bbbfbb6af8e3d526f4af16456f004ff1ffaaab27"
    sha256 cellar: :any, arm64_sequoia:     "5b451b311553c04578548e0fe39953dca58dda18faec637518be30abfc3225fe"
    sha256 cellar: :any, arm64_linux:       "0791a81b9b19cc45fc662d344685a78ae6111ce7a3e29479734dc04b31b30e6b"
    sha256 cellar: :any, x86_64_linux:      "b0f59a1f8b7a9c1453213e7def96223dc5695faac7809af79954d371dcb61f1a"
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
