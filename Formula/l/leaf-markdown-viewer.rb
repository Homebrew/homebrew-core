class LeafMarkdownViewer < Formula
  desc "Terminal Markdown previewer with a GUI-like experience"
  homepage "https://leaf.rivolink.mg/"
  url "https://github.com/RivoLink/leaf/archive/refs/tags/1.29.4.tar.gz"
  sha256 "b212851d2c1e7528bf7d4ea03ddf8e16dea1530e485e35512dcf66ab35bf8c8f"
  license "MIT"
  head "https://github.com/RivoLink/leaf.git", branch: "main"

  bottle do
    manifest_sha256 "0330ee5c3b3c866979b82552107db6c102ddf1fe133bcb6fc24e74fb21b55e00"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a240125d1770e479542b97962bd044e644a0f0c97d71cb792db9500df20220a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c22bebb1ffb7e30ce6b76cf07d652d85218ee63f39cb5a3a440b51916cd46a60"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ec6c92ad2f51cea56daf374f911454253af9c5f140d6fc93e94fe51a99735777"
    sha256 cellar: :any,                 arm64_linux:       "b2dbaecdcbdf2432ebce423052a1ae5a4b10f58cb0a4002cdc052553289ff1eb"
    sha256 cellar: :any,                 x86_64_linux:      "0dde592b70681f9daf94504133d3253cc103dc3cbd6320908fc17573b5924805"
  end

  depends_on "rust" => :build

  conflicts_with "leaf", because: "both install `leaf` binaries"
  conflicts_with "leaf-proxy", because: "both install `leaf` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    bash_completion.install "completions/leaf.bash" => "leaf"
    fish_completion.install "completions/leaf.fish"
    zsh_completion.install "completions/leaf.zsh" => "_leaf"
  end

  test do
    (testpath/"test.md").write "# Hello\n\nThis is a **test**."
    output = shell_output("#{bin}/leaf --inline test.md")
    assert_match "Hello", output
  end
end
