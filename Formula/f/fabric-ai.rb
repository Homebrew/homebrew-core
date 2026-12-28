class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.674.tar.gz"
  sha256 "d68b91fafeb785e349926fcd36777a17253f6b20087b1129c1967b54763a2bd4"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "e4ae493d1dede92bad2d6eb993fa3f02d26247aa6d8f777a2e47d14548ab2262"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4a053e5f57dfbb7935e5b5e7a44e582f640a0152bdea400344056dbd6cee44d3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4a053e5f57dfbb7935e5b5e7a44e582f640a0152bdea400344056dbd6cee44d3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4a053e5f57dfbb7935e5b5e7a44e582f640a0152bdea400344056dbd6cee44d3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f93e1b5729e50a470a8a0d35b62292ad7581cdfe99a7b8c87f85f953f6116ba9"
    sha256 cellar: :any,                 x86_64_linux:      "1dba4e4d244078df8e0c3ec1d50c71b61782d16c2cc6b52f820d916a0a985eb6"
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
