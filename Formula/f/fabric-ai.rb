class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.682.tar.gz"
  sha256 "b2462868b8abec1e2949dc92ab2bbb99524138687be4f871c9f0e8e3db07aef6"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "a48706eb142140f907026ff0b043d9714f0bdc5188ddd6062bfe17146a360181"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6954d8e95cb03ef748df93d941798861915152986b45ff47f898d343f3f50bcb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6954d8e95cb03ef748df93d941798861915152986b45ff47f898d343f3f50bcb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6954d8e95cb03ef748df93d941798861915152986b45ff47f898d343f3f50bcb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8eb9ec1641a12501f0ae3411b665facb22e89d62d6f95f49751b134da8039bbe"
    sha256 cellar: :any,                 x86_64_linux:      "8dd74314333e7956d7a6353ff7f446829c2e502c3b94a78d2737d2b3168709b5"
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
