class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.612.tar.gz"
  sha256 "ff07b521d385844a02b1e40aa52844c5eb473edfe5298b73c190e27d588bdadc"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "0aef0b49ddf6e217e4e7a96f2b82a6acf7cc1de7ed1dfa9cc7f709860da6249f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe0054353f7ca2abac7a2bc4a9713a39c6bf0bc4976bced3364db8cc7b3dda33"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fe0054353f7ca2abac7a2bc4a9713a39c6bf0bc4976bced3364db8cc7b3dda33"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fe0054353f7ca2abac7a2bc4a9713a39c6bf0bc4976bced3364db8cc7b3dda33"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b895d167a5f867ffd1f0466fc768532353b99ca7f20574e0eaeddc801d86b4d"
    sha256 cellar: :any,                 x86_64_linux:      "0983e25661e9b56a5b26eb5512c5e68a08b4f04bcd129f26756bae75dd7f0085"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/fabric"
    # Install completions
    bash_completion.install "completions/fabric.bash" => "fabric-ai"
    fish_completion.install "completions/fabric.fish" => "fabric-ai.fish"
    zsh_completion.install "completions/_fabric" => "_fabric-ai"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fabric-ai --version")

    (testpath/".config/fabric/.env").write("t\n")
    output = pipe_output("#{bin}/fabric-ai --dry-run 2>&1", "", 1)
    assert_match "error loading .env file: unexpected character", output
  end
end
