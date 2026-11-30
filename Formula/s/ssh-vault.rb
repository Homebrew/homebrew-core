class SshVault < Formula
  desc "Encrypt/decrypt using SSH keys"
  homepage "https://ssh-vault.com/"
  url "https://github.com/ssh-vault/ssh-vault/archive/refs/tags/1.3.12.tar.gz"
  sha256 "5f7f216d7eff7c1407edda086c7198451c1b4fbcc46ebdb885e6091a21c6e3b3"
  license "BSD-3-Clause"
  head "https://github.com/ssh-vault/ssh-vault.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "416ae75db41e7319587e98d7c485c9700808fe0b96b29ea6740c0906d7c0db70"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1ceed36e5b8ce4c3c42eb11cb64a4de6047d57a9d538172e2c1947079789b600"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f1135e7b82254c5bc5694b600c5c8d67a011734067e213bb218c8c766b6891c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "15981640c524c3281a0eaea1ce229f08d2d4575029db602cbb2fa3f5e8227348"
    sha256 cellar: :any,                 arm64_linux:       "3b8d2996078eefc48af51e6682c4b74549f7af5c21c7ff2becb30fe04f6090e2"
    sha256 cellar: :any,                 x86_64_linux:      "2a8e6d76d8c22de935b8961784e5c5e621b7da103a9156d0b07b4c3f06a737d2"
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
