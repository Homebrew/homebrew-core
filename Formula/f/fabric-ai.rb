class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.685.tar.gz"
  sha256 "d873885125aa7e5f16300ed089d18f2c8c1f3c56ad24afd85e0cc313d24ff434"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "32c92491af7f209616c8bcb5eec2d2d8c75f435c9271a385195d0ca13336a3e6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e06faf49c2e6b79625f8a5b1578ea891edaa24b88e88438a7b9d309e2fa39a8c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e06faf49c2e6b79625f8a5b1578ea891edaa24b88e88438a7b9d309e2fa39a8c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e06faf49c2e6b79625f8a5b1578ea891edaa24b88e88438a7b9d309e2fa39a8c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dea44adcd553b710484f7bf711bae4c33143957a7297aa8e8d762a0a2db50196"
    sha256 cellar: :any,                 x86_64_linux:      "5fd452b6d28335dbe1ea1f472aa2a0e4f8daaa16f4aac7cbe9197aae402f1812"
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
