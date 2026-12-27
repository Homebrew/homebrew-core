class SshVault < Formula
  desc "Encrypt/decrypt using SSH keys"
  homepage "https://ssh-vault.com/"
  url "https://github.com/ssh-vault/ssh-vault/archive/refs/tags/1.4.1.tar.gz"
  sha256 "3d7fefe34c102743580d5c4a73a2ec65867ad11e1963449dd6b1b6c03b55a0f7"
  license "BSD-3-Clause"
  head "https://github.com/ssh-vault/ssh-vault.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "a47290239ccff28ec01971f6457423f461df8b762c919aed1f41d6fa32d13201"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4c1695a0b639d4573df35187bc4bc76b529029ed0dd2d12a2c5e916ab7bf5962"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7d7ad26e198062a7f978e11d7db12fdc802747a16e41901b91e0872502e41308"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "35cb704b73c1a52068c9ca0fe60592cbbeec058c24ac29043a308ebe962905fa"
    sha256 cellar: :any,                 arm64_linux:       "8d1ba4b0ba5604589df17163ccd75d436ed81bb4931f6ea2ae5f99674b2e7b96"
    sha256 cellar: :any,                 x86_64_linux:      "9780ae25af4a3d5cd449425fd149fbfa8a9b23486633843abfe8fd0696b22ba7"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    test_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINixf2m2nj8TDeazbWuemUY8ZHNg7znA7hVPN8TJLr2W"
    (testpath/"public_key").write test_key
    cmd = "#{bin}/ssh-vault f -k  #{testpath}/public_key"
    assert_match "SHA256:hgIL5fEHz5zuOWY1CDlUuotdaUl4MvYG7vAgE4q4TzM", shell_output(cmd)
  end
end
