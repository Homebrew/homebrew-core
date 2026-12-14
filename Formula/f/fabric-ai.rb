class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.607.tar.gz"
  sha256 "65e57f335f37f4b3ee090dbdf61b1fb0b9b3e98256684dffc97ae2a9b9575020"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "33ace234016c410356f7bad596c2c90659d201dfea0b2781cb1368d5d4ce41cf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ca55f2cc0ae344b27c49e97f539f4571fc89bc1e92cf95cfb106457f2d1c0853"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ca55f2cc0ae344b27c49e97f539f4571fc89bc1e92cf95cfb106457f2d1c0853"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ca55f2cc0ae344b27c49e97f539f4571fc89bc1e92cf95cfb106457f2d1c0853"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fe978ea1a7cfaa4168fa0a14b070474eeac146bb0097fa8b299122e0acb929e3"
    sha256 cellar: :any,                 x86_64_linux:      "f7889f1a03a0be37230869db26fc51446181fd215e1131a09cbc13974219d2d9"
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
