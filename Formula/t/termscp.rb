class Termscp < Formula
  desc "Feature rich terminal file transfer and explorer"
  # https://termscp.veeso.dev is not accessible, upstream bug report, https://github.com/veeso/termscp/issues/420
  homepage "https://termscp.rs"
  url "https://github.com/veeso/termscp/archive/refs/tags/v1.2.3.tar.gz"
  sha256 "ec3f9f01200a3c948c5acd738ed6a7f227e902c7448caa07beefcc37f0e3efcf"
  license "MIT"
  head "https://github.com/veeso/termscp.git", branch: "main"

  bottle do
    manifest_sha256 "1936996c0e2c57bd949620fbcd929b060e5cbdf93aee23b8b4184eb47e5e6ab0"
    sha256 cellar: :any, arm64_golden_gate: "5ceb1ce1f912b20db2e996c1b947cb78c776bd11e9356fa5ff78376ed0640bfc"
    sha256 cellar: :any, arm64_tahoe:       "a06e03c870553a33727df80995d0f1aea07a28bb377344dc4b6fc33de7ec23c2"
    sha256 cellar: :any, arm64_sequoia:     "33cf57a04070e3dc951ce8ad2c89cf0c68524b6d730c363e054394729b4aa33d"
    sha256 cellar: :any, arm64_linux:       "27077e7d19ce0983f8fb57070b50da46bd9a11913d7991a9f6f0b8201f839140"
    sha256 cellar: :any, x86_64_linux:      "de59381b028f7c3d8594f60cee2660e6f137231c12b832d0daf6c78a2317f7fd"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "openssl@4"
  depends_on "samba"

  on_linux do
    depends_on "dbus"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args
  end

  test do
    require "pty"
    PTY.spawn(bin/"termscp", "config") do |_r, _w, pid|
      sleep 10
      Process.kill 9, pid
    end
  end
end
