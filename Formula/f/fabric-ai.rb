class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.608.tar.gz"
  sha256 "1746938d246b986d764a3a28033414a64405f3384b7b7e0ca80483f70fde8351"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "b92596e09320ef7e19cc392885e9a0163dd10f7d4b6c030d9ac428469d90d2a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3ec50569881caa1e047c650662649510115ed222f4ae24383a531106fc36e0de"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3ec50569881caa1e047c650662649510115ed222f4ae24383a531106fc36e0de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3ec50569881caa1e047c650662649510115ed222f4ae24383a531106fc36e0de"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3bad3bebe2aef74f70d74165bf5a3eb896c2695cd10761b8c6cc9fe1a754a1a6"
    sha256 cellar: :any,                 x86_64_linux:      "8ec417a4719a6f790f08cf869f7de4526917075ff3fa7b3cdadff537f433b3ac"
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
