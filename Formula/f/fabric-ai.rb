class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.685.tar.gz"
  sha256 "d873885125aa7e5f16300ed089d18f2c8c1f3c56ad24afd85e0cc313d24ff434"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "616921cbeeb15663ad773626cc9fe25d5a3548ba2bb83624b444dcd214ee568b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "03d0fa4a1797249d3d9ae409abf618f0dd10bd794d4b1d9fa890ecf996538b0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "03d0fa4a1797249d3d9ae409abf618f0dd10bd794d4b1d9fa890ecf996538b0b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "03d0fa4a1797249d3d9ae409abf618f0dd10bd794d4b1d9fa890ecf996538b0b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a3ab80ad727b9d11af6250ca23e02f47e4309e57586ae20cae250af2e6819da6"
    sha256 cellar: :any,                 x86_64_linux:      "f0e098c83d3685e06f00c4fc2c1adaf3da9205ce97be85e3f70405aff7570a5e"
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
