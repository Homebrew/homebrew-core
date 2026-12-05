class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.590.tar.gz"
  sha256 "e8163a9a33ad4c2dcafc034b17d47ef9fcb3cd763b195abeba7d4addea9e8833"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "11b0681143b766fb516b52c99ef5b7005e5b2ffc632401b97affc0fdd848da2d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "22074efa74ba1501ecf2d5fb8c46b12268c1098a03f1e90672b00e90b516a293"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "22074efa74ba1501ecf2d5fb8c46b12268c1098a03f1e90672b00e90b516a293"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "22074efa74ba1501ecf2d5fb8c46b12268c1098a03f1e90672b00e90b516a293"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "758aa35dbbe4fae6ef5fb44d3617cd8b38fadcf2fcc008fa27719e3d95e3fda4"
    sha256 cellar: :any,                 x86_64_linux:      "567dd07a5921c685744073cc93317522402d9619a79e3687a399d21d53ee4c39"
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
