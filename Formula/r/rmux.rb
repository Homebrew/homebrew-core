class Rmux < Formula
  desc "Terminal multiplexer with a tmux-style CLI and daemon runtime"
  homepage "https://rmux.io"
  url "https://static.crates.io/crates/rmux/rmux-0.11.1.crate"
  sha256 "e25067f7ccb5a51f0cc3fb813bfb5d1aec9bc7186e5163f4352b8b6e4902f7ee"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "363c5e91e1cbaa08f17e34ab486e1f8e235b4210f0793e5e2859e5f1d025344a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "75ddef8afba88d06e1c76323a0252a4fe872e10e2cbd9d8ad91afe5d2849a259"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e06fd641321c7486ef2ea58931b8bb0d377b23f8dee7ccb313ea00f60cdc691e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "73a06a84f57b9e367a10dff4370a0923902b8c9b6dccb747f0c289e7178b20f3"
    sha256 cellar: :any,                 arm64_linux:       "c164c6bac880c0f6c3088148e85deb35f41d535a0d08e62ea6929be128d2e4bb"
    sha256 cellar: :any,                 x86_64_linux:      "082c9471c7c652c983dbed5d2b1a1b4f6e6c1c54a825de3cbd8692fd849a81bb"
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
