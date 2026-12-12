class Passt < Formula
  desc "User-mode networking daemons for virtual machines and namespaces"
  homepage "https://passt.top/passt/about/"
  url "https://passt.top/passt/snapshot/passt-2026_12_04.a39d958.tar.xz"
  version "2026_12_04.a39d958"
  sha256 "664e4c8dc7fddf7acc250685eeb39ab0fc4c9d4e3ea2ab135ec226f5d0864a50"
  license all_of: ["GPL-2.0-or-later", "BSD-3-Clause"]
  compatibility_version 1
  head "git://passt.top/passt", branch: "master"

  bottle do
    manifest_sha256 "3d9f780a67d1e8d6a41dd425048dca8424af817d5fdf8d9c2819372174cb6c99"
    sha256 cellar: :any, arm64_linux:  "84e903dc86f2a9dac1184f198f819200be13d0934d0f56255b8834cc1590d4ed"
    sha256 cellar: :any, x86_64_linux: "0d5593538b8c3e9eb22297fd9075acb1d2124d87ca1630a1ee0318bdc474d9dd"
  end

  depends_on :linux

  deny_network_access!

  def install
    args = ["prefix=#{prefix}"]
    args << "VERSION=#{version}" if build.stable?
    system "make", "install", *args
  end

  test do
    require "pty"
    PTY.spawn("#{bin}/passt --version") do |r, _w, _pid|
      sleep 1
      assert_match "passt #{version}", r.read_nonblock(1024)
    end

    pidfile = testpath/"pasta.pid"
    begin
      # Just check failure as unable to use pasta or passt on unprivileged Docker
      output = shell_output("#{bin}/pasta --pid #{pidfile} 2>&1", 1)
      assert_match "Unable to create user namespace", output
    ensure
      if pidfile.exist? && (pid = pidfile.read.to_i).positive?
        Process.kill("TERM", pid)
      end
    end
  end
end
