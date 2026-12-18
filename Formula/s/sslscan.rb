class Sslscan < Formula
  desc "Test SSL/TLS enabled services to discover supported cipher suites"
  homepage "https://github.com/rbsec/sslscan"
  url "https://github.com/rbsec/sslscan/archive/refs/tags/2.2.5.tar.gz"
  sha256 "d4a8761c4fb6c73daaa631e93294ce9b60cc68efcb6259be215429eea8362c31"
  license "GPL-3.0-or-later" => { with: "cryptsetup-OpenSSL-exception" }
  head "https://github.com/rbsec/sslscan.git", branch: "master"

  bottle do
    manifest_sha256 "03b4d4e2f6207c8a67e986c6240c9e24caa884397e66afffbef968f7fe2d0a2b"
    sha256 cellar: :any, arm64_golden_gate: "ab1cd115be2cb0fb4684f1e7680ad9dde5d7711d27042a96f91db150615bb481"
    sha256 cellar: :any, arm64_tahoe:       "13e5ebba607c61b3bf97ec935d3cd24dbfb11756d241850ec36c46472b62a8fc"
    sha256 cellar: :any, arm64_sequoia:     "deda227d7ef2f62cb3a7af21e75a49d346676f76fe407caacf4090fd0ea0de49"
    sha256 cellar: :any, arm64_linux:       "ae0fb13302229523d99ea36f8c952a50d868128e7f555fbb1e1e7e224797ac00"
    sha256 cellar: :any, x86_64_linux:      "f606da952ddfada2638395c942bdf4d822ec8324a6cb026d6f081c624da82d73"
  end

  depends_on "openssl@3" # TODO: OpenSSL 4 issue - https://github.com/rbsec/sslscan/issues/361

  deny_network_access!

  def install
    system "make"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/sslscan --version")
    system bin/"sslscan", "google.com"
  end
end
