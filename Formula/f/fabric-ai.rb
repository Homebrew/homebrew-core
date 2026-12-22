class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.624.tar.gz"
  sha256 "51a03e70d1fc7d7dd2b921e542fc1bf4ee106eb01ffd8e07ae7fc4478ae2ac93"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "c6a465e214acd09e54fa07ca722f6d11cf63a825d7a57d4c0e561f46866b69e9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a7c050704733e13fc914582a2e547217ef495207adfc5a8b65c16673f79c663d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a7c050704733e13fc914582a2e547217ef495207adfc5a8b65c16673f79c663d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a7c050704733e13fc914582a2e547217ef495207adfc5a8b65c16673f79c663d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "eaf2c53e9f106ac239094c130c5d2e22e1ee56b008665ac07fc5bc1feac9182f"
    sha256 cellar: :any,                 x86_64_linux:      "8d06bccda6b48e11dc9fcd227bad3a6acb7f8488e85fd5b4a56793a7e3b00bc0"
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
