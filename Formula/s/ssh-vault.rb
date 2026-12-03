class SshVault < Formula
  desc "Encrypt/decrypt using SSH keys"
  homepage "https://ssh-vault.com/"
  url "https://github.com/ssh-vault/ssh-vault/archive/refs/tags/1.4.0.tar.gz"
  sha256 "7ed259405a660ba9cd60f3edb537459aec4fb3457ac79ba429238711614fbdcf"
  license "BSD-3-Clause"
  head "https://github.com/ssh-vault/ssh-vault.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "c611322ed24b5a9e3069031010de7cb722a16d61b179b48d6981b085fd59b70a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "212b8780cc463e68f1f3a9b672e9982ecd30b953b4a3a297d5603d6fe6722b8f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "39643caeebf590dcd64cd2f07041ebcd030dd300cd3519eef299504518db519a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aafc14074a550fac8bc1f0fad5d8cb4a8788ee4c2b670b8acdb92f3df6ca1d3e"
    sha256 cellar: :any,                 arm64_linux:       "c328f526632a9a1b2b344a6b25641d7a05674fc9f9e7871d7e5583f666c6ed1c"
    sha256 cellar: :any,                 x86_64_linux:      "c7b7141e6eedf050427c14abd19bf822880aaa20d5823feba975994d860f360e"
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
