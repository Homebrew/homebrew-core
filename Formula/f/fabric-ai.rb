class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.601.tar.gz"
  sha256 "f9158059b6b146586a84e9887f987a1385927e9d73247b1c822fe177d690b462"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "c695536cb1fe6871e58c492593a3523245cce00319b17c860a0e0c19b76ca4fb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "929f4783a236a1e85733483e3d22d2e535fe3595a71946f84935512537353196"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "929f4783a236a1e85733483e3d22d2e535fe3595a71946f84935512537353196"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "929f4783a236a1e85733483e3d22d2e535fe3595a71946f84935512537353196"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3f9bc0a49d8e40f1338dda3b2778872dd88c9b59570e15fe09a1647863ff81ab"
    sha256 cellar: :any,                 x86_64_linux:      "485d88dffd0a310ad57a9f21b14313a7e957d2a59b51ad78fa1c459602c9a46a"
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
