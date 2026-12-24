class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.628.tar.gz"
  sha256 "96885651698d6b622d3cb4cf798044064db0caa3fc0150e4b216b7e106d9d006"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "9242bc1a502b30b11dd9c0d461d456db63560bd1a25f0da62bfdb5612c97e961"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e0553d935571df7f3cf90064cf215ca6215b32fa0b0a5f9829fb8dc75b85c4d4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e0553d935571df7f3cf90064cf215ca6215b32fa0b0a5f9829fb8dc75b85c4d4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e0553d935571df7f3cf90064cf215ca6215b32fa0b0a5f9829fb8dc75b85c4d4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e601a9e0497e6774c08e3c1ad775a742c291f01e777e23776a05cdbd006f4c5a"
    sha256 cellar: :any,                 x86_64_linux:      "f3de3b5c9616eaf1a1eb7219350ec55c003c422f61c6d9da6e8699b566dca09c"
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
