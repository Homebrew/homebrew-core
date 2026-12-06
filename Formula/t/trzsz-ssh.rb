class TrzszSsh < Formula
  desc "Highly OpenSSH-compatible client with extended features"
  homepage "https://trzsz.github.io/tssh"
  url "https://github.com/trzsz/trzsz-ssh/archive/refs/tags/v0.1.29.tar.gz"
  sha256 "4408da4e7b3b716114524d3ea21964bed7f336227bf80d2012b5b5c7827b4cbf"
  license "MIT"

  bottle do
    manifest_sha256 "fa45ba2678fdea04365c102a45a90d1aad0a50727f82485f36372d99c2dfabbf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd85e56bbea2b4f064fed4fae9772927194375851023cfe99633cc27f8426626"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cd85e56bbea2b4f064fed4fae9772927194375851023cfe99633cc27f8426626"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cd85e56bbea2b4f064fed4fae9772927194375851023cfe99633cc27f8426626"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "797e495faf3724d7c9e0ab96f653f4575fbf7d0642ca41f741a05492b21061d8"
    sha256 cellar: :any,                 x86_64_linux:      "958da2434f449f9c52c7a8f17298d33c5a80a3d1b5505e796100bb0dd5cf6033"
  end

  depends_on "go" => :build

  conflicts_with "tssh", because: "both install `tssh` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"tssh"), "./cmd/tssh"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tssh -v")

    assert_match "invalid option", shell_output("#{bin}/tssh -o abc 2>&1", 11)
    assert_match "invalid bind specification", shell_output("#{bin}/tssh -D xyz 2>&1", 11)
    assert_match "invalid forwarding specification", shell_output("#{bin}/tssh -L 123 2>&1", 11)
  end
end
