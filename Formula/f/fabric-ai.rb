class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.596.tar.gz"
  sha256 "f9cd8ca85d7ae522721259e02073734bb088f2fd4b97e2f98a362af8c166f4af"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "5628d5c8cdb826bdfdf528f4d50693e835f2045a2770de8135a461efab0509a1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2add295fc39e92d79754a1d91549e464df9dee60c41036bf1ed0301b5930e6d0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2add295fc39e92d79754a1d91549e464df9dee60c41036bf1ed0301b5930e6d0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2add295fc39e92d79754a1d91549e464df9dee60c41036bf1ed0301b5930e6d0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d88e79800a44942ac2f843a1d9ffccc094531791aa907ce40268f64d92ba38f2"
    sha256 cellar: :any,                 x86_64_linux:      "3e1d000615f1e6e48007de66d815c5e771795aa2620bb66ad25395ddf988a65f"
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
