class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.587.tar.gz"
  sha256 "a01539fb85b674be6d51f972941a739b60b5e6cd0d55575a50d11d86e0124b63"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "8e322a83e314db0cb7d7ba5c4af0668d99f71a2b06165ccc65ba50cc7ad729a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c104e4cf8aa97a17d8c3685a428eefe4060a01c656eec11d05a4b5fc6a4f21e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c104e4cf8aa97a17d8c3685a428eefe4060a01c656eec11d05a4b5fc6a4f21e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c104e4cf8aa97a17d8c3685a428eefe4060a01c656eec11d05a4b5fc6a4f21e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fa33b73d1fe766fdd380423518bed1b4460b3d44a1254a602118caf5fc2de1de"
    sha256 cellar: :any,                 x86_64_linux:      "e32f36cb1da045593c9de6d0761a0c0fc41934fd3ab5f5350fb676fe0b9165ec"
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
