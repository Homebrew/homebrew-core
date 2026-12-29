class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.688.tar.gz"
  sha256 "0409706dcc4c40a2c82c57e7295ca58b9dbf74551c2d55c40d387c9890af4205"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "d8138086be1898a93963b49ba20c91dd851099f43bdb92bc0a536d115d9167b0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5e0d1db9f43e64c7b4f6a692358a3b17b9469d0132a352ddd8b5aed22aba8332"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5e0d1db9f43e64c7b4f6a692358a3b17b9469d0132a352ddd8b5aed22aba8332"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5e0d1db9f43e64c7b4f6a692358a3b17b9469d0132a352ddd8b5aed22aba8332"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c8b7250c696e9331fb3de95f3b25c0a780fa8291548d290df47a7d24edf17cbf"
    sha256 cellar: :any,                 x86_64_linux:      "1c445a2d4866b4a6ed6a87c65c76876d73a06c4c688d9071eb0df57974fad7ec"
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
