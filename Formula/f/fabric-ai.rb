class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.594.tar.gz"
  sha256 "0d0a999d0a36f287aea673ed46e79801dfd4b82190a1829136792abfb0b51ee0"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "8b5285732cf0ad70c5a022819277992bad3a4fa60ca8fdbbda8cb5ee8a33f35d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "58a815ed201e9c13828303658acff5a9b1e88ba8dd7a75704b5738bceb139831"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "58a815ed201e9c13828303658acff5a9b1e88ba8dd7a75704b5738bceb139831"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "58a815ed201e9c13828303658acff5a9b1e88ba8dd7a75704b5738bceb139831"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "60133d431ee61e2bdc6b4f55ee72e7756933ec2c27d1db46e4890fdf17af3cf4"
    sha256 cellar: :any,                 x86_64_linux:      "be64538d0dbde7c3e70d9a5fb255032e3288e1594a76a03fe041aadcab36adea"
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
