class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.668.tar.gz"
  sha256 "2d69c3436219eaf513d99769e226060ddf54266afe1280ca31a09f80f747c1d8"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "d2077b911b1c722dd0c24fab389c4fabdd220bf23f415289bae5484669312343"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7ba84d59eaa163949741c3cbb8abe4dfaef3320f5376315b0aa8480cb4b8c44a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7ba84d59eaa163949741c3cbb8abe4dfaef3320f5376315b0aa8480cb4b8c44a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7ba84d59eaa163949741c3cbb8abe4dfaef3320f5376315b0aa8480cb4b8c44a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "646d55b477fff4d57aac67015717b5a9bdbe674bfdb3c851c1737071c375ff49"
    sha256 cellar: :any,                 x86_64_linux:      "8ed954bfd0940ea7e80a5e6a0d86ed27d8e2bd65c9567d1f512b0950daa48cc3"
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
