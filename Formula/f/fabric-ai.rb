class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.609.tar.gz"
  sha256 "f48f3b1dc53550b4ee7596b47e4204b09be3b9c08ddf505fd69c72f8477d93f8"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "eec0df0dfdff1c92329a3aa6b028058a4407d05d9bb172bbf07daeb30f5a9289"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b611bfc997dd9c40fc35f12a5cf482db14efdb527558f2c13aca500296412374"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b611bfc997dd9c40fc35f12a5cf482db14efdb527558f2c13aca500296412374"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b611bfc997dd9c40fc35f12a5cf482db14efdb527558f2c13aca500296412374"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9aaea8b9c76b2009d86000ae29f300e99d5e49a0c05f465222faaba74a0ef59d"
    sha256 cellar: :any,                 x86_64_linux:      "0c97138879d2a85b426a70b9596dbe5a589a812a800dd5e5a51b3c6ae73fce52"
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
