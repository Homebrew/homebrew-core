class Lychee < Formula
  desc "Fast, async, resource-friendly link checker"
  homepage "https://lychee.cli.rs/"
  url "https://github.com/lycheeverse/lychee/archive/refs/tags/lychee-v0.25.0.tar.gz"
  sha256 "2f14efc086a63bb71f0b40be9d6d9d0abf78e2d7f20dca39ba031ac0045d430d"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/lycheeverse/lychee.git", branch: "master"

  bottle do
    manifest_sha256 "4c96f2b2d6a64e8010a7c24fe341b472f891fa87620a46a2f14cb98e7df20158"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e6c5b7088d9b0d6d47d0e57c1f1b03af54399e781772f7d5917aaa472297164"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5d9320c4e049d94db82b4737cc7d1b40f015567b9b0ab05e0e4d898a400cbe2f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4336b80e6ce7e153a4a4a02eaf604a5c1850d417fe52a226e3192bce30cccc41"
    sha256 cellar: :any,                 arm64_linux:       "047ca3560b61000bed6c2af3a914e7c347ca590c6c5aecb6a17fb0305826bc9f"
    sha256 cellar: :any,                 x86_64_linux:      "aa90c3d638f9f1027e7a9b742fe691f3ff8fec136d2c1d061feb5ed14bc8ddf6"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "lychee-bin")
  end

  test do
    (testpath/"test.md").write "[This](https://example.com) is an example.\n"
    output = shell_output("#{bin}/lychee #{testpath}/test.md")
    assert_match "🔍 1 Total", output
    assert_match "✅ 0 OK 🚫 0 Errors 👻 1 Excluded", output
  end
end
