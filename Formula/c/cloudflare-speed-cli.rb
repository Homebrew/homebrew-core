class CloudflareSpeedCli < Formula
  desc "Cloudflare-based speed test with optional TUI"
  homepage "https://github.com/kavehtehrani/cloudflare-speed-cli"
  url "https://github.com/kavehtehrani/cloudflare-speed-cli/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "35955e9952e0b25f9333653e1e761b3a48f5f7d3a59a1c2c0c172da662346420"
  license "GPL-3.0-only"
  head "https://github.com/kavehtehrani/cloudflare-speed-cli.git", branch: "main"

  bottle do
    manifest_sha256 "9a5808745105e9a4c37669eebf05c36c7f55a5744e6f79d7c4a708e8fc116ef0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ac12875781a56f61abc475aa96cc9a5dd34654fcb64caedfe19558e7a1f0760e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "695ae97106db1183e5f18cd8d614e1b21d1f786123c625340d8a3e1b24822648"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26efeb9343ddc29f1fc6bc123a1044ea0f495b46f45ab4600c59e58c1f0db899"
    sha256 cellar: :any,                 arm64_linux:       "777008fcac470706344d8a850eadf5c4e8f078907da610c1af5a28570cad47c7"
    sha256 cellar: :any,                 x86_64_linux:      "f1c9fc12d84c0b457f4083f4055409d27aa91c267238871b0ca5645068061c6d"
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
