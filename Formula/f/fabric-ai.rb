class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.673.tar.gz"
  sha256 "a8b67953d68d3550f2750d37832a19873474209ae97d4ef3d6877cc446108871"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "40b203bdadace3e0fb4d6b1f1ed30d43e5860d4d0570e05d2b8c9e3041ad0016"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "11ae2e4dd0403537a977f93fb2c254fe0cce44311f3d0666cb7d8b8bc9e0a536"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "11ae2e4dd0403537a977f93fb2c254fe0cce44311f3d0666cb7d8b8bc9e0a536"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "11ae2e4dd0403537a977f93fb2c254fe0cce44311f3d0666cb7d8b8bc9e0a536"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ab7ea725be7f77806ed73d4ec2284c5838ba343ca48b63dd8aa5d0dbf610d994"
    sha256 cellar: :any,                 x86_64_linux:      "702a62bdddebba26d2e6c0d27421771e4a175a6a6fd984b5d2e9e3c0ffd360d9"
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
