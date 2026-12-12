class Pkgsite < Formula
  desc "Documentation server for Go packages"
  homepage "https://pkg.go.dev/golang.org/x/pkgsite"
  url "https://github.com/golang/pkgsite/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "8982b7d644e5c78323d5543eaeb8cc6d1bf7057d4822ec9c6bcdfd9881ec8f8e"
  license "BSD-3-Clause"
  head "https://go.googlesource.com/pkgsite.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "99042f193d1590bb639f1b7b18811ebfac8034769d10c9f63e028d5edea6a908"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "527871b5897f71687a88664f52e36638e7a9935e642e16f9432fcdc31ae1583d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "527871b5897f71687a88664f52e36638e7a9935e642e16f9432fcdc31ae1583d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "527871b5897f71687a88664f52e36638e7a9935e642e16f9432fcdc31ae1583d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a6bbf1e23bca1556f402fa745df6002b0b242d8e4315216156c3d5336d741069"
    sha256 cellar: :any,                 x86_64_linux:      "f433027282b793ad80afe0652189bc76544e2ca4ba80f393780f663342e8da72"
  end

  depends_on "go" => [:build, :test]

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/pkgsite"
  end

  test do
    require "socket"
    require "timeout"

    port = free_port

    testmod_path = testpath/"testmod"
    testmod_path.mkpath

    (testmod_path/"go.mod").write <<~MOD
      module example.com/testmod

      go 1.26
    MOD

    (testmod_path/"main.go").write <<~GO
      package main

      func Hello() string { return "hi" }
    GO

    with_test_process(bin/"pkgsite", "-http", "127.0.0.1:#{port}", "-cache", testmod_path) do |pid|
      Timeout.timeout(60) do
        loop do
          TCPSocket.new("127.0.0.1", port).close
          break
        rescue Errno::ECONNREFUSED
          sleep 0.2
        end
      end

      raise "pkgsite exited unexpectedly" if Process.waitpid(pid, Process::WNOHANG)

      package_output = shell_output("curl -s http://127.0.0.1:#{port}/v1/package/example.com/testmod")
      assert_match '"modulePath":"example.com/testmod"', package_output

      symbols_output = shell_output("curl -s http://127.0.0.1:#{port}/v1/symbols/example.com/testmod")
      assert_match '"name":"Hello"', symbols_output
      assert_match '"kind":"Function"', symbols_output
      assert_match "func Hello() string", symbols_output
    end
  end
end
