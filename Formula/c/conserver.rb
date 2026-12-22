class Conserver < Formula
  desc "Allows multiple users to watch a serial console at the same time"
  homepage "https://www.conserver.com/"
  url "https://github.com/bstansell/conserver/releases/download/v8.4.2/conserver-8.4.2.tar.gz"
  sha256 "5cb66b607e4755c6d4ae59bf87d7ed6b79c08486d031c3d0f46f9460c3b3c23b"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6d604ff405deaf6d0f3e761784df012c483733aeadfb5b9a138799b4ed69c2be"
    sha256 cellar: :any, arm64_golden_gate: "d9d2eaa153c6498baeb6920d5f125064ebfd6dd379da51e997b8004310f71539"
    sha256 cellar: :any, arm64_tahoe:       "c0e829d6182a32928e3d9411ec521f975b9ddef45ffe5505a99b9d04963f96d5"
    sha256 cellar: :any, arm64_sequoia:     "f4e88f54141f16a03008d4f41cfa842a3a4fc4570c2e5e9c2cd71794ee9fc133"
    sha256 cellar: :any, arm64_linux:       "bdfd25ee2c291e40e70150e412542d5308200ed5faf0eb6c14a68b3233a3bc51"
    sha256 cellar: :any, x86_64_linux:      "7d51b618ca78c0936532b2376e72d5f1e9a611882dbc4a9747de5d59619636c6"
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
