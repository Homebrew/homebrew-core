class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.620.tar.gz"
  sha256 "f2d45269c2e04cdb62c131ed7da56d38b9875d56dd766e0e653e27971ff27139"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "b766cf871874f2f0cd7eecb6abc32cca855387daf1bb17ebfdaf22de99e789b6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3461d0587b1383e8d2693d96e6fcfe0ad2aafe1fc995eb69a0a02538f7b1baf3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3461d0587b1383e8d2693d96e6fcfe0ad2aafe1fc995eb69a0a02538f7b1baf3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3461d0587b1383e8d2693d96e6fcfe0ad2aafe1fc995eb69a0a02538f7b1baf3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "adb1a8754d55cccbe896cc541ac89ceecc5eb63cb0ebb610441d44ac37cc63ef"
    sha256 cellar: :any,                 x86_64_linux:      "70d061335b888b24880586b2544604b67cd04bb30007bf8a62c03b3972f01526"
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
