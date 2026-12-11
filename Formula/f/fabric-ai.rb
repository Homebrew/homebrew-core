class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.599.tar.gz"
  sha256 "8f2c51beedad084a831b99d805f084e480617fcd10e128da88a7d7af4332cccd"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "52dd40b083967c6475faf20c82a91ef6bea2ded3b6efb305053fd356604f0ff5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "683cc0bd3ced1014db7ddb0ffd94b49907ffaf458c5047c61cc9521b41f21c23"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "683cc0bd3ced1014db7ddb0ffd94b49907ffaf458c5047c61cc9521b41f21c23"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "683cc0bd3ced1014db7ddb0ffd94b49907ffaf458c5047c61cc9521b41f21c23"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "61eb30c23e30ccfada74a90eec49fbbd70827143d07ba3cdc4a246239002cc49"
    sha256 cellar: :any,                 x86_64_linux:      "28cee74eef852873adc4d3439410825d4e13f24e290f90d99ec3debe033437ff"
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
