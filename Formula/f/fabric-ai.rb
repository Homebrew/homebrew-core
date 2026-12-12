class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.601.tar.gz"
  sha256 "f9158059b6b146586a84e9887f987a1385927e9d73247b1c822fe177d690b462"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "68b519d0137e3cfa1544bf28a5ed25c102288390c0ffe00d009e871bc9e18089"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab741b94f1d089c67ca9c480a77fd6cb48bb749d305e6f54cb769174c67166c8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ab741b94f1d089c67ca9c480a77fd6cb48bb749d305e6f54cb769174c67166c8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ab741b94f1d089c67ca9c480a77fd6cb48bb749d305e6f54cb769174c67166c8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e57b127e074443656bde00a7d9c9ee3653602c55b47ede06d89452adae39474f"
    sha256 cellar: :any,                 x86_64_linux:      "7eef0a83698fd7a0b0bf4ddb78edec029424953f35ed5da7cebc9aed3c9f145d"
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
