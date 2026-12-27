class Conserver < Formula
  desc "Allows multiple users to watch a serial console at the same time"
  homepage "https://www.conserver.com/"
  url "https://github.com/bstansell/conserver/releases/download/v8.4.3/conserver-8.4.3.tar.gz"
  sha256 "6b4dd80c0fc5ca8d567e42f2110a6657ddc4ad4d2e0ead0eac83aaf7214e3c5e"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fd4905263ef99714384a8e86ee57ff865c84e5c653f7c50b32bd1c5cc37662ea"
    sha256 cellar: :any, arm64_golden_gate: "3db9167e996cc9b211bd38cf6316058aca40cb0a662531774342a2fc5375f563"
    sha256 cellar: :any, arm64_tahoe:       "4690f0529e35ade890d94933cd5b865a848a929fd5b040e1b940e4dc5f3eda6f"
    sha256 cellar: :any, arm64_sequoia:     "293dacd4192b7a8a19627a68685cb2f2d4dca66568dd65cc79f556d98f7bd57c"
    sha256 cellar: :any, arm64_linux:       "31dc5ae22b95478f93967fd4f63a5e5b7ee358c5ff9642c5c17a8611eac9775c"
    sha256 cellar: :any, x86_64_linux:      "f848f63a146bdf942dfbb06d78ea78963012bba0539c10dee2dc43f3328b280c"
  end

  depends_on "openssl@4"

  uses_from_macos "krb5"
  uses_from_macos "libxcrypt"

  conflicts_with "uffizzi", because: "both install `console` binaries"

  deny_network_access!

  def install
    system "./configure", "--prefix=#{prefix}", "--with-openssl", "--with-ipv6", "--with-gssapi", "--with-striprealm"
    system "make"
    system "make", "install"
  end

  test do
    with_test_process(bin/"console", "-n", "-p", "8000", "test") do
      sleep 1
    end
  end
end
