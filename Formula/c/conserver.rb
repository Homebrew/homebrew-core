class Conserver < Formula
  desc "Allows multiple users to watch a serial console at the same time"
  homepage "https://www.conserver.com/"
  url "https://github.com/bstansell/conserver/releases/download/v8.4.1/conserver-8.4.1.tar.gz"
  sha256 "e0f1542f880359475bc39ff9b68977860607e305f7b80d17adaa12ee232ed2dd"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "212c4da1c77f98d640022ba906a0f71972eb6dfe2c7afc174ee1ba9fe96d17fe"
    sha256 cellar: :any, arm64_golden_gate: "f9e03a368c237f85db097892dab1a798532dc3ae7afc738dcee2a791ab036e34"
    sha256 cellar: :any, arm64_tahoe:       "7df331b2808289db6726731b5e04d3840cd26ee7989533ca379a3ed486f249d8"
    sha256 cellar: :any, arm64_sequoia:     "5be683889b4e9b6c48887e6ceeb6a3a3118ca391f93fadd6c44568e79f09f031"
    sha256 cellar: :any, arm64_linux:       "634221f6cf567b8f8abe84ecc10a04b9dbc17bfc0e1bca940c5c73b0b0507283"
    sha256 cellar: :any, x86_64_linux:      "21de136b56218a4f552a6d6ceba366538513ea5ce03ede4fc5e92140a1a73932"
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
