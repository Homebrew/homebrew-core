class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.592.tar.gz"
  sha256 "34938bfc3bc96ed2bf400bd2050c2d5ee40bbbb6731c0d774e62f4386c43b0a1"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "bd07c43436cf2fe77c705763d9883caccb54bf7c39f44c2055eed2079aa89669"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8fa4973398076ee59ca36f8a6122d5395ada0a7d2ab362089ca3f979cfcf8c08"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8fa4973398076ee59ca36f8a6122d5395ada0a7d2ab362089ca3f979cfcf8c08"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8fa4973398076ee59ca36f8a6122d5395ada0a7d2ab362089ca3f979cfcf8c08"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8b18c0c65cea1a75e574c234f9656f72300c63efd103f3913dc7be58aaa4034d"
    sha256 cellar: :any,                 x86_64_linux:      "a489528a82c5830374707453346764f7434371cc1582a3c51700ba655056e85b"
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
