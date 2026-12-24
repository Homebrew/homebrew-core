class Openrtsp < Formula
  desc "Command-line RTSP client"
  homepage "http://www.live555.com/openRTSP"
  url "https://download.live555.com/live.2026.12.23.tar.gz"
  mirror "https://download.videolan.org/pub/videolan/testing/contrib/live555/live.2026.12.23.tar.gz"
  mirror "https://pkg.freebsd.org/ports-distfiles/live.2026.12.23.tar.gz"
  # Keep a mirror as upstream tarballs are removed after each version
  sha256 "6af5c50cf0f3f3f6cbf3fe06aa1523799666c7d85054dc45078467ecf3aef4d7"
  license "LGPL-3.0-or-later"

  livecheck do
    url "https://download.live555.com/"
    regex(/href=.*?live[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "deb8843a1502094912581472e82cbc2f09abceac7abfe1c9468fc654bc56fe30"
    sha256 cellar: :any, arm64_golden_gate: "70f9c27ebb99ce289709edf8039ae268658efe7fa4bb50d48d6afc9921b4a476"
    sha256 cellar: :any, arm64_tahoe:       "82c9609a88f38bf8bf722d818d0f92d6de80037c319317cd8cfd95d2039af91d"
    sha256 cellar: :any, arm64_sequoia:     "4975eccca77a3baf8871ef37447d2118b22fe18198ee2f6c3a14f08eb4ea223a"
    sha256 cellar: :any, arm64_linux:       "5d7cc0ad3f1f5fafba44c821c10e3c1d04eb3b2865087d6a1c12f794a14b2ea0"
    sha256 cellar: :any, x86_64_linux:      "a71cfe0cb0f5366db00dab01a5a98ccbdd4de19cf97213f732aa87ea60497771"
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
