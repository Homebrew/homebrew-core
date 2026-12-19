class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.619.tar.gz"
  sha256 "04a2afae8429e66697468b261c83702db9b3bcdca7667d738a7fbbde834a4729"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "ba378805cc40151891c1ac8446a91e673841886693ab1db5e714af39bf321b37"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "05c5c3868932f39a60ca639ea6c8765bc8f9f5b0ebe033c6158e69bbf9036ca2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "05c5c3868932f39a60ca639ea6c8765bc8f9f5b0ebe033c6158e69bbf9036ca2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "05c5c3868932f39a60ca639ea6c8765bc8f9f5b0ebe033c6158e69bbf9036ca2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a466f229eb7c6d0f32a13c7b8109704c69a62c7d871aeb2c828d6d009998a094"
    sha256 cellar: :any,                 x86_64_linux:      "d324c85225463dca9cf777f68e0f076c9b1ba8f994135b459d2d84e12e656cf3"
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
