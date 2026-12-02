class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.588.tar.gz"
  sha256 "abd0b3d36a7b559d67f441dc18c6452f230bba115bc002b73471f31c098c2b71"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "b15ea178e399061cdec908b8e93800a19da8dcd382381fc0c2809f6defb1c618"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6fda7915ec7507715dce84e6f3192e13d1ca42a750d50403143011fa3246f4d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6fda7915ec7507715dce84e6f3192e13d1ca42a750d50403143011fa3246f4d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6fda7915ec7507715dce84e6f3192e13d1ca42a750d50403143011fa3246f4d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0b27dd5043a754111a2eb636f7fc26c7bb360abc322747399815e6e5b2796a29"
    sha256 cellar: :any,                 x86_64_linux:      "67c427253503e2536755c3e32a97699acbedb63584d3c3e254f2f6cec5e8e81e"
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
