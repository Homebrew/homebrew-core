class Conserver < Formula
  desc "Allows multiple users to watch a serial console at the same time"
  homepage "https://www.conserver.com/"
  url "https://github.com/bstansell/conserver/releases/download/v8.4.0/conserver-8.4.0.tar.gz"
  sha256 "7ca0ecb8d290ef019495071d4567da7f7a8193e634e9feb1127e6b4afd6da70d"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ad1048e32512dc56528f4759e7441fc5ca0c33dec4fb18bf9418c66b1563cfb7"
    sha256 cellar: :any, arm64_golden_gate: "e4fa0d08cbe8dab5c85ac3101d5ab4449c81845c3b43f484a2e7ecb8710e1885"
    sha256 cellar: :any, arm64_tahoe:       "91dee7ddcc14217f409a36dfde845ac2b89fb53a1c109ffe5ff59ad6b8da4b3d"
    sha256 cellar: :any, arm64_sequoia:     "e4ff5462ebc9f51c5266a6b909d3818f0cf080a3dd59993e13bb4e5927c7648a"
    sha256 cellar: :any, arm64_linux:       "b537a8fcfc274cf56abbba6a0f294f730db1cc3b0ee79adaf4a899652bf48d20"
    sha256 cellar: :any, x86_64_linux:      "127fa8f6879b46efed36b4727425573cc26f3a1611597e487448a8aa620a16d7"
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
