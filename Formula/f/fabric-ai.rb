class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.587.tar.gz"
  sha256 "a01539fb85b674be6d51f972941a739b60b5e6cd0d55575a50d11d86e0124b63"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "98338bfc375519da5e2d03c5d4570dd4423de7034c49700058a68e9da17e376b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "925cd80463330f5fb5b1bb749bae29dc2b7767906ff3dd592c413ee61d8e1dd1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "925cd80463330f5fb5b1bb749bae29dc2b7767906ff3dd592c413ee61d8e1dd1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "925cd80463330f5fb5b1bb749bae29dc2b7767906ff3dd592c413ee61d8e1dd1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6b7b89b96af406f982fa7d4d118a1f6b45e5511c48c32df30e685e279fc0fc32"
    sha256 cellar: :any,                 x86_64_linux:      "a704258d7e0dae4d2bd3ba2b1cd8aa6735b0f4b099f82ade69c873ee4cb07a90"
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
