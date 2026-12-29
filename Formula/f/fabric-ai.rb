class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.695.tar.gz"
  sha256 "195b6ef46a16840ce64102b2826225178cc3552c818d154746f2822eee5bae9f"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "ea7b33318935824e1e34170ae2b11355d3409833f28d3b3823b81d7bcce2a662"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1301801e77217b55e801ab15c0ba17553f9f9edfcf23382802e08973d8fed6b5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1301801e77217b55e801ab15c0ba17553f9f9edfcf23382802e08973d8fed6b5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1301801e77217b55e801ab15c0ba17553f9f9edfcf23382802e08973d8fed6b5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "98681c5542654b94d6db27766d9a628f4a4bf318bdc44caf463cb1464a9f6bb3"
    sha256 cellar: :any,                 x86_64_linux:      "5cd6adfa5d27272330255d0c4eb2f5a27bf08587e1b26c372449db7382e92ea5"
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
