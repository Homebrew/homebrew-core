class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.681.tar.gz"
  sha256 "540eeb8be39d1afbd9b72a2dcf5fda05c5c12f083e121c6024f767c78053e4ee"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "5fa0fc5a19042cad2dce675f3bd886b5dc851717b931bea548aaf48f71684b85"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3aa39770bad5bf2e8ef58ab618dbd39ddb74a394f6f5f51e2e8c2cf656f790a8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3aa39770bad5bf2e8ef58ab618dbd39ddb74a394f6f5f51e2e8c2cf656f790a8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3aa39770bad5bf2e8ef58ab618dbd39ddb74a394f6f5f51e2e8c2cf656f790a8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9042906f521c8efc8efc18dadf7782c22df081e6423187682bc1aebf69fd1baf"
    sha256 cellar: :any,                 x86_64_linux:      "44e3df21e996c0e3a15bd40729f8a64e005968d43c94406fc7667b8ff853e9c2"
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
