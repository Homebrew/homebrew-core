class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.617.tar.gz"
  sha256 "af806a93ca6d4aa8c74ce3f8723c5e062cf56ede0e4ae0330b08dc2137c26568"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "b8af8cabcc438af8c25c58d3b7f988d4e28a283a98b760823aa95f8a645add6e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "427d51b58639471bdf948dea771763eacb1c6d60bc201cf6aa951f42937b4020"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "427d51b58639471bdf948dea771763eacb1c6d60bc201cf6aa951f42937b4020"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "427d51b58639471bdf948dea771763eacb1c6d60bc201cf6aa951f42937b4020"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c33b84277b7f16188823781dc20e538163c7cb739bf79bcd9c3f6ade8c8fb148"
    sha256 cellar: :any,                 x86_64_linux:      "77407e2ecde20d951588abe35d7f5504b0db0a696acbe41122e3cbec8edb95ba"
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
