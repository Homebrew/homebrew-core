class Muvm < Formula
  desc "Run programs from your system in a microVM"
  homepage "https://github.com/AsahiLinux/muvm"
  url "https://github.com/AsahiLinux/muvm/archive/refs/tags/muvm-0.7.0.tar.gz"
  sha256 "3cf9ffe550a01ed6438d1f0a4ab31a5b98af4855655f603f71a84d57e7913c3f"
  license "MIT"
  revision 1
  head "https://github.com/AsahiLinux/muvm.git", branch: "main"

  livecheck do
    url :stable
    regex(/^muvm-v?(\d+(:?\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "effe52866d10fa37f8769b67d8ad6f8f79e84951fdb2a40c840c24eb6326a31a"
    sha256 cellar: :any, arm64_linux:  "28e12df27e2a3b4d3cbcd768315f085a2b869fc3944afb7e507e2e4408ce2e17"
    sha256 cellar: :any, x86_64_linux: "8b0e0f97bc48d993e26113207f8c7c18109092515261de84866a27ddc1306bbf"
  end

  depends_on "llvm" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libkrun@1"
  depends_on :linux
  depends_on "passt" => :no_linkage
  depends_on "systemd" # for libudev

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/muvm")
  end

  test do
    output = shell_output("#{bin}/muvm --gpu-mode invalid true 2>&1", 1)
    assert_match "Expected drm|venus|software, got 'invalid'", output
  end
end
