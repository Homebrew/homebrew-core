class CloudflareSpeedCli < Formula
  desc "Cloudflare-based speed test with optional TUI"
  homepage "https://github.com/kavehtehrani/cloudflare-speed-cli"
  url "https://github.com/kavehtehrani/cloudflare-speed-cli/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "35955e9952e0b25f9333653e1e761b3a48f5f7d3a59a1c2c0c172da662346420"
  license "GPL-3.0-only"
  head "https://github.com/kavehtehrani/cloudflare-speed-cli.git", branch: "main"

  bottle do
    manifest_sha256 "851317fb6831e10316f12489b37e177a1ea1da5c32543fd72afcaec5574b1ed9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c8a02063343317ec1fd81b4582a4926f3a0599c68bd179f146633b223c51ce8b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3fbf70c6b3eb6a72749cc1701f78f9f4fde07be0b4345aa99746df9a4fa5c8e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "908298ca68b05c00cc65f3d7bae0c79d1cf95d2e0a2f2fb1d4c72b35ffbd4b92"
    sha256 cellar: :any,                 arm64_linux:       "9415508eec39b71d669221b73d952b934c6dbfc8456525b7a194d7a59c08fc36"
    sha256 cellar: :any,                 x86_64_linux:      "d95a2a8660e5ca2c9c1f268f2841c2a176a74b57698e69b972b9e53b1f894178"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cloudflare-speed-cli --version")

    output = shell_output("#{bin}/cloudflare-speed-cli --json --skip-diagnostics " \
                          "--auto-save false --download-duration 1s --upload-duration 1s")
    assert_equal "https://speed.cloudflare.com", JSON.parse(output)["base_url"]
  end
end
