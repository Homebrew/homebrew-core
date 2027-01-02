class LeafMarkdownViewer < Formula
  desc "Terminal Markdown previewer with a GUI-like experience"
  homepage "https://leaf.rivolink.mg/"
  url "https://github.com/RivoLink/leaf/archive/refs/tags/1.29.5.tar.gz"
  sha256 "cad5ad5060dc5a1b3f33c8997337a196ae031bd1bec87c2aeb31ccf39f1c652f"
  license "MIT"
  head "https://github.com/RivoLink/leaf.git", branch: "main"

  bottle do
    manifest_sha256 "fd83c5542b08ffcde4ee6c37ff49a13270adec064a773d80c0de87c188247a6a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "143833eb8e20fbde575b7462a245c91b012ce184273d61b614bccd1521a64b67"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "664216b774a627ef1d0bf62c860c10563d4bc7730b7b70de2ec77990cb51045e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f43898e23ff7303947c020448dc6e45ff282a9e6319acfaa45d08594bd75e3ca"
    sha256 cellar: :any,                 arm64_linux:       "b9f87f6c1d8f1275a1d316c3c18fc729fe67fbef4a1e13dd5e46ba61623ffabc"
    sha256 cellar: :any,                 x86_64_linux:      "602a01d55a992baba7fd551760fee05939dadc97ad59247c1a7647d821de3ba8"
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
