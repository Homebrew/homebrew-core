class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.622.tar.gz"
  sha256 "cd2ecb37c08dce47092822ad81539b1860bc945c4a8f30c61c792d99b16f3072"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "b3f15bb30a54c2e2f5a3dba1bd54897ccaa4cbb405ed90866b21a180ba4ae280"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "00321281a345abd3d50784e8f04186e72c36f1e520fad01821f998d458b9fcf7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "00321281a345abd3d50784e8f04186e72c36f1e520fad01821f998d458b9fcf7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "00321281a345abd3d50784e8f04186e72c36f1e520fad01821f998d458b9fcf7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4b8658b607527d25eb22c8e3b400965d7c8ce2be4c5cb6e2e20f75cc54beb2d3"
    sha256 cellar: :any,                 x86_64_linux:      "c1fca957c7604d64a82a9582735fc1e80885b06c6fc325d15a28afd95de2d988"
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
