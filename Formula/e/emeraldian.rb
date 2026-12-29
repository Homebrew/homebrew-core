class Emeraldian < Formula
  desc "Terminal UI for Obsidian vaults, with a graph and an assistant"
  homepage "https://github.com/iamrohithrnair/emeraldian"
  url "https://github.com/iamrohithrnair/emeraldian/archive/refs/tags/v0.10.6.tar.gz"
  sha256 "e506b337864da1ab12003d986b2b8989ea95aacb56e193a195049e2709d8203f"
  license "GPL-3.0-or-later"
  head "https://github.com/iamrohithrnair/emeraldian.git", branch: "main"

  bottle do
    manifest_sha256 "1679f04aaabfd4355a6160895aa173705a09b3302b01cbb7427f73073abdb5f5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "42fc59bc0b6d154784eae1ca0daf444734cf5750c8cd5c0b2bf5e2c6f309f777"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dc5f9848f3b677d3fd9e79917a8ec3a3dfe25fc96647f53c8ff024d5a0250a81"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "10e4fc3a75149111c94ebef730c75f554f70bebd525a7408feb17aeb37abf43d"
    sha256 cellar: :any,                 arm64_linux:       "c124c4d57076f84da5a9474dfd8bd5efa233b5b94fd2c24750d8441d851fc8bc"
    sha256 cellar: :any,                 x86_64_linux:      "5fe5cd47ce1d5595d147e972a4e7d4e848c522439ee27f8f59fdf97e460db4be"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/emeraldian")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/emeraldian --version")

    assert_equal "No vaults are registered with Obsidian on this machine.\n",
      shell_output("#{bin}/emeraldian --list-vaults")
  end
end
