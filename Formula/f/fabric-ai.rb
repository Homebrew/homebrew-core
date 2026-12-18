class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.617.tar.gz"
  sha256 "af806a93ca6d4aa8c74ce3f8723c5e062cf56ede0e4ae0330b08dc2137c26568"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "2d67a3cb851b5bdec90df973e9b4c2220f7bd6f65e574dab96e24509c85152c9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "824331b8efe73eb8cc16c44c18d8206cb48e9e472a8f4a8478b810d164f06dd4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "824331b8efe73eb8cc16c44c18d8206cb48e9e472a8f4a8478b810d164f06dd4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "824331b8efe73eb8cc16c44c18d8206cb48e9e472a8f4a8478b810d164f06dd4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ca2bfb798e520a112f761f19a3680816c025bbfd63cbf7c06514634a9d4a2ebe"
    sha256 cellar: :any,                 x86_64_linux:      "1cebb2ba660071274b7941c2050d69e7d92cac8f8feb1b45221031ead4b7f99f"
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
