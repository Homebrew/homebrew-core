class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.606.tar.gz"
  sha256 "0882e3e016c3fad5dac7962faadb2c69863805243ab06b146af30b761d92ca03"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "7fc17bf6e1fb8279daf0d0c1b4a64757d5778e25a39c1e4292eaf6b9a64e51e9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f7c77a1b86f1569963f770b8048cfa565ea04bfba52c43d954b1ddd901de411b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f7c77a1b86f1569963f770b8048cfa565ea04bfba52c43d954b1ddd901de411b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f7c77a1b86f1569963f770b8048cfa565ea04bfba52c43d954b1ddd901de411b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bb3e3fed654f8be904ee41355688c5ae639338a4aafa775d0b7f7c3f8613a091"
    sha256 cellar: :any,                 x86_64_linux:      "33a505ce4b1868efefeddb91259c573406fe966701bad8c54e35e51d97274f18"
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
