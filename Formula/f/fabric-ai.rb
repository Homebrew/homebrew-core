class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.615.tar.gz"
  sha256 "d3620eb27e1dec115f7f49ddfca5de7d0dac2037f8c55ceaf0473c86ac11a731"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "0ff6cca628570adca79267e6927dec40ef990ddf124b48675d08c1856a7bb713"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2edb336cc6909c98a8bbefb93a4be4939962aba6a00857ad83837525f37e9a7d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2edb336cc6909c98a8bbefb93a4be4939962aba6a00857ad83837525f37e9a7d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2edb336cc6909c98a8bbefb93a4be4939962aba6a00857ad83837525f37e9a7d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "79084dead1deef9dbbbf4705cb0c4e1eed48b4707b58a07d98431c2999b19b7e"
    sha256 cellar: :any,                 x86_64_linux:      "4bc4d3ed043aeceae0b7d218d89fa4b4c512f52733df930c8b53fc8e6d93c2b9"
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
