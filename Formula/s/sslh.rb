class Sslh < Formula
  desc "Forward connections based on first data packet sent by client"
  homepage "https://www.rutschle.net/tech/sslh.shtml"
  url "https://www.rutschle.net/tech/sslh/sslh-v2.3.2.tar.gz"
  sha256 "827a558843ee532c028c7bd1ea3f85a711d3472004a8f9a1b6258c9f20e12900"
  license all_of: ["GPL-2.0-or-later", "BSD-2-Clause"]
  head "https://github.com/yrutschle/sslh.git", branch: "master"

  bottle do
    manifest_sha256 "601bf5ed6482528dbee99aada3a8aa35f1c5bb9f81076e6f2e8b748730b4714b"
    sha256 cellar: :any, arm64_golden_gate: "227c38ec71ea623de0bd66f4c8fd0678aa707843e7a2a6141afab234093ec99e"
    sha256 cellar: :any, arm64_tahoe:       "4b1de8277466477b448c08660db2a05a82ca98a43d401d3677f9c40d9fba7099"
    sha256 cellar: :any, arm64_sequoia:     "ee7edf5e69f505308f5d49fa33235bd6e01114e7df1959ad70bdaa40be866aa0"
    sha256 cellar: :any, arm64_linux:       "4e388eb434d4ff1642cb57af627433cf9e6365d9c4990f503c2fb49021945071"
    sha256 cellar: :any, x86_64_linux:      "cc6de5c14a353aaaceda9cc147a31145c2f2d58f76f095bfa53bb6c6ee6b1884"
  end

  depends_on "libconfig"
  depends_on "libev"
  depends_on "pcre2"

  allow_network_access! :test

  def install
    system "./configure", *std_configure_args
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    listen_port = free_port
    target_port = free_port
    pid = spawn sbin/"sslh", "--http=localhost:#{target_port}", "--listen=localhost:#{listen_port}", "--foreground"

    fork do
      TCPServer.open(target_port) do |server|
        session = server.accept
        session.write "HTTP/1.1 200 OK\r\n\r\nHello world!"
        session.close
      end
    end

    sleep 1
    assert_equal "Hello world!", shell_output("curl -s http://localhost:#{listen_port}")
  ensure
    Process.kill "TERM", pid
    Process.wait pid
  end
end
