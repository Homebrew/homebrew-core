class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.697.tar.gz"
  sha256 "7d006d7f021c6911e51eda4e94504a4f4f2f98fffeba5b893b6f1f6211b308b5"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "011e5940ddf57eabec74dfb14112bf89f8daebd096f8839b1172f8c0337580b7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "64ffef4ad2ca2c0296a77b541666df99992f4e53eee6e2f309426ae80d161eca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "64ffef4ad2ca2c0296a77b541666df99992f4e53eee6e2f309426ae80d161eca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "64ffef4ad2ca2c0296a77b541666df99992f4e53eee6e2f309426ae80d161eca"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "21982acffeaf0c1f02155f50a031e2725c0a8cf2e6568b720f1f5f70e1c23eae"
    sha256 cellar: :any,                 x86_64_linux:      "c15905be3a32e2996e36bb1fed426f7cf02530e992aa4dcfb2c36775ca774319"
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
