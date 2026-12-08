class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.12.08.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.12.08.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.12.08.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "8a7503bcee3f194c7a10cb737c66f402a508c99b0fa84601dbcffd5b3949f75e"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f5e5efaa01ccbbc3cc71365e7a58bc7ec0ae1d99ee0b9dc8d8451680d577df3d"
    sha256 cellar: :any, arm64_golden_gate: "4360c642c42925659113fa0167872588806725935efc5262ca0f24974f41ed6d"
    sha256 cellar: :any, arm64_tahoe:       "4ec0f012b6857c1128e197929c73dacf6f93eb857f0db8397e9fca2683755e7d"
    sha256 cellar: :any, arm64_sequoia:     "d089bc8ae13a08f23c763f2b29aff5dca7f7fdca361a433acfede4d5d35eff28"
    sha256 cellar: :any, arm64_linux:       "e63843597a8cb1515a722d6575e2d7bca8290cd60596d02ad65fa41fd5b78896"
    sha256 cellar: :any, x86_64_linux:      "480633bf1a9ff7c13dd70f3de1d4129ee5f0d011022c91c075c4c9538f54798c"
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
