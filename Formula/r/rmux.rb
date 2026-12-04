class Rmux < Formula
  desc "Terminal multiplexer with a tmux-style CLI and daemon runtime"
  homepage "https://rmux.io"
  url "https://static.crates.io/crates/rmux/rmux-0.11.0.crate"
  sha256 "a4a2adb4cf6cfcf925edd66c99ec3fedec9d10342261b25418cc4f0d7c670900"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "583e02e5fa9c49526dd26cf04a65872ede424a00921b2b3247293a5353fc517f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4aa7d0f7d60a772a562ff43c4a9c07c0ef4d21549f6b594d09d15bc9031776cd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d5774bf42c0e4e54f5ae5bf21ac0cc49f8c222afd700c4479f0cfe3365daadf8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "30472c9ba7cafa08c4e8f468a7b2c7d4377c722721385aa1295e6d42a5c7c2d9"
    sha256 cellar: :any,                 arm64_linux:       "0abb5a840f7dc8108a5e0198b9e770bdeff1de02b24985f6bb43d6591b6da16f"
    sha256 cellar: :any,                 x86_64_linux:      "bf26d253d59d2eec48273fee2cf8361ab48620c14b5854a3df88bf95d93892e0"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    man1.install "docs/man/rmux.1"
  end

  test do
    assert_match "rmux #{version}", shell_output("#{bin}/rmux -V")
    diagnostics = JSON.parse(shell_output("#{bin}/rmux diagnose --json"))
    assert_equal version.to_s, diagnostics.fetch("version")
  end
end
