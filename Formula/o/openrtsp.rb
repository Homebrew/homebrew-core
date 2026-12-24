class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.12.24.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.12.24.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.12.24.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "bdd2ccf54e0e12cd3a4b60093ee35da80c62d0039a91da8e1fb6eeb8c97e8419"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f7edcdc64455a0072488bb73ea628fc7c1bad0e35c04f5c28dfe83c8932a9f15"
    sha256 cellar: :any, arm64_golden_gate: "37fe86f447231bf42f764d70d847397711ee8c47db03ae9444624c5ce95811d3"
    sha256 cellar: :any, arm64_tahoe:       "7a837eb51e2d709c579f8c09524d50ec28f75940038d6938f5dcf9eb48e1934a"
    sha256 cellar: :any, arm64_sequoia:     "82234b98566c23876003a620ab0a778d23e085bb63d75ff77b68d271ee7e9d64"
    sha256 cellar: :any, arm64_linux:       "a708be88b3b4cce9f2b923913af2071b063705378f8d00efd53c2152b70bd02c"
    sha256 cellar: :any, x86_64_linux:      "bffb41aac78c3c6371f924a51ad3a222d8244d5ce35edf2a8aba9881dfc01cd7"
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
