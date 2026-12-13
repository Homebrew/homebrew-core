class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.603.tar.gz"
  sha256 "ee5214037b1af3f1ca2decd73178c3cd4999fffe839e3fc841c6311c0cfe7c31"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "52e4d29cbd97b087854d007a4fd0c6392335d161f92b9346cfa5f88c55033145"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "689e7db159d70e7ff765c107204c3989005f33a49fad64e86456297aadaa11be"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "689e7db159d70e7ff765c107204c3989005f33a49fad64e86456297aadaa11be"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "689e7db159d70e7ff765c107204c3989005f33a49fad64e86456297aadaa11be"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8e65575ea5e9915ad7b6b86e76ee96c0d8645603c79ba8451e86be27d9fb6b17"
    sha256 cellar: :any,                 x86_64_linux:      "765b7fa398c80d8c1259c2d37b1a8c06b2cba52c6b12871f51e35081bf92801e"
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
