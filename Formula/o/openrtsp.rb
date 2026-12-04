class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.12.04.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.12.04.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.12.04.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "de382d1270076a3b5cbf27954d990609b54985e887f4177f7172064afaa46888"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "45f3ab82a1152020025363eb6e833c0f2b9832fdbfd9df27c5e93fe211308263"
    sha256 cellar: :any, arm64_golden_gate: "653625a1a5f4e9a693c977277c548e83d618d5d34864a854e32301532f9c5b47"
    sha256 cellar: :any, arm64_tahoe:       "1f42fe54e9c25767cf046165bb1f4a23885b7e8f7f9fcce0a736348417942aad"
    sha256 cellar: :any, arm64_sequoia:     "0e54f55834b988cb0906afee2513b5302b5e002cd1a882000900c0ef7b8a8631"
    sha256 cellar: :any, arm64_linux:       "1bba22c97682a037773473837fbfd0a65eac0af9e642d5fa689b0014dd21ed57"
    sha256 cellar: :any, x86_64_linux:      "ef732587a8d49a02672d66018bab2a7e4ea7faeefcb9f6904cc7370d7756a918"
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
