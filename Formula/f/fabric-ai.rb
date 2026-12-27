class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.673.tar.gz"
  sha256 "a8b67953d68d3550f2750d37832a19873474209ae97d4ef3d6877cc446108871"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "d4f7375bfedad64df0268e314e2a23a3ac42a6406ca807bbbb5e5668efc90e38"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "182dff187abab7cddddb459a0b53f3f318ebc1963b467b5594e9e2e6d038319d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "182dff187abab7cddddb459a0b53f3f318ebc1963b467b5594e9e2e6d038319d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "182dff187abab7cddddb459a0b53f3f318ebc1963b467b5594e9e2e6d038319d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f57b6f54e0392a451cf877450fc9d6f8523ac1741a02a2e3b7f428f5ee74e861"
    sha256 cellar: :any,                 x86_64_linux:      "3e320d18eb5925b8d16f8056bfd9a3f3594679fa5527ed60255128fb5cc9cac8"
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
