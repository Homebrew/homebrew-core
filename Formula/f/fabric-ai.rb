class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.606.tar.gz"
  sha256 "0882e3e016c3fad5dac7962faadb2c69863805243ab06b146af30b761d92ca03"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "7749df95b87dc10609e6182ae6dac23ad13f9e962be5cd53e637d8e5b5e96198"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8e32e702691f6aa9c3cf111c10047740d96204fdd5b281867fb92f0d94ab5b4b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8e32e702691f6aa9c3cf111c10047740d96204fdd5b281867fb92f0d94ab5b4b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8e32e702691f6aa9c3cf111c10047740d96204fdd5b281867fb92f0d94ab5b4b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e2cef8f9581e823070259c1752865b7f4328e26cb53a21acfd7990b0f27de7a3"
    sha256 cellar: :any,                 x86_64_linux:      "6dbd61c0d27afd69eb1d300c3eee01ecfc8ea8cde8360d323ae88208bb93981f"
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
