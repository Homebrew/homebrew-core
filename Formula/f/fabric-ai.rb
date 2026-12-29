class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.688.tar.gz"
  sha256 "0409706dcc4c40a2c82c57e7295ca58b9dbf74551c2d55c40d387c9890af4205"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "629c041c3848d5e108c86dcaeca505fd02a22d7f6eaa0d4013cad3867da9735f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9f5cdb6e47ea05b285507508faed6aff92c10735119c06d0708cd7ab4cc66ef4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9f5cdb6e47ea05b285507508faed6aff92c10735119c06d0708cd7ab4cc66ef4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9f5cdb6e47ea05b285507508faed6aff92c10735119c06d0708cd7ab4cc66ef4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3403f1752d81f2eedd4b9a06ac45aa19abcd2026a1c2cdb4b23314314cac65fe"
    sha256 cellar: :any,                 x86_64_linux:      "6cbc2624cbb526c5684ece2a50fc7e8908580c4a4fdaab2c4ec6e1e40c02e8bc"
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
