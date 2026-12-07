class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.595.tar.gz"
  sha256 "6fb82ce329d9506c73649c958f18a2f5e4e2fcc4c49aba069cb1e7599a2d1f0e"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "d4f901b39d09a4348588637fc2e15e2026372c2217b926b1649d4012d34918f2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "df0d89fb719def9eab60caa9c3f605c9941e003c9f10a05d4b0544fb0ef21f99"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "df0d89fb719def9eab60caa9c3f605c9941e003c9f10a05d4b0544fb0ef21f99"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df0d89fb719def9eab60caa9c3f605c9941e003c9f10a05d4b0544fb0ef21f99"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c57f7c1cb13935f88d6bbddef312022bd2f85f5b25c3eb9f606e656fce1b1684"
    sha256 cellar: :any,                 x86_64_linux:      "cd8088b841358f72943f8e33ea4ec90164b76c5fe5c5769518e454fcba679a6d"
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
