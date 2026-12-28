class Passt < Formula
  desc "User-mode networking daemons for virtual machines and namespaces"
  homepage "https://passt.top/passt/about/"
  url "https://passt.top/passt/snapshot/passt-2026_12_23.4f22a85.tar.xz"
  version "2026_12_23.4f22a85"
  sha256 "2698ffd31210ebb101cfcae26b548b1de7f0876fc1c9b3926ccfd8c7d4624362"
  license all_of: ["GPL-2.0-or-later", "BSD-3-Clause"]
  compatibility_version 1
  head "git://passt.top/passt", branch: "master"

  bottle do
    manifest_sha256 "7a054484ae26dbc5806a3abdcc26201af23d674311cd338eb1c0c98881078892"
    sha256 cellar: :any, arm64_linux:  "6a88120f02cc6a83707a4c863de15440605b3a89f02aef11f5c6d19ab4d8523a"
    sha256 cellar: :any, x86_64_linux: "cdbf966c928340bfd28b3a52dab7e4d86c2c7d4c061f82d9d8c175cfb67851c1"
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
