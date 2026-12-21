class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.621.tar.gz"
  sha256 "f351e7d598a1af0aca7cf783e7f0e37d63bd8806a53c7d9f6137726777ce5167"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "9ae1928d8d1019b8727283553575201e6a95bc2f461d3b64fc1423557a19e870"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "32e9a38a7414b144758ab2deffcb9ae2cbc0d57fb09c1fb6601c66da15025469"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "32e9a38a7414b144758ab2deffcb9ae2cbc0d57fb09c1fb6601c66da15025469"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "32e9a38a7414b144758ab2deffcb9ae2cbc0d57fb09c1fb6601c66da15025469"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "890229c2f272822b2447c71969c7c27b7294b27c3555593ee74d5b44b635a0f9"
    sha256 cellar: :any,                 x86_64_linux:      "a8c06e04027d8b906deccc901b939cab47d05cf9ae8ced94fdda81cdacb7bcf1"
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
