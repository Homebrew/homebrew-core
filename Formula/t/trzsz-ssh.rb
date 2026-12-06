class TrzszSsh < Formula
  desc "Highly OpenSSH-compatible client with extended features"
  homepage "https://trzsz.github.io/tssh"
  url "https://github.com/trzsz/trzsz-ssh/archive/refs/tags/v0.1.29.tar.gz"
  sha256 "4408da4e7b3b716114524d3ea21964bed7f336227bf80d2012b5b5c7827b4cbf"
  license "MIT"

  bottle do
    manifest_sha256 "79d46c2b2ceddfa9ee5941b9adc063238f217e3e1210a2fb6d18257cc16d4a5b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6534901c33779a98847d5ff76145ef5abcd142109b20b1b031ef281481fb9417"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6534901c33779a98847d5ff76145ef5abcd142109b20b1b031ef281481fb9417"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6534901c33779a98847d5ff76145ef5abcd142109b20b1b031ef281481fb9417"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f1f6be5cdcb9eb92e2928063a899660d19aa638fc824ac38353f51be021a639d"
    sha256 cellar: :any,                 x86_64_linux:      "4b47fabc6d406e90e1b54c40e24f7477fa147249466abf1a1ebd10c85d9bc59c"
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
