class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.612.tar.gz"
  sha256 "ff07b521d385844a02b1e40aa52844c5eb473edfe5298b73c190e27d588bdadc"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "1f1a546f084bc610b0d409015a662af5315a8f92ec3fcfa4b26d6bf0a6201875"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "54a4f0c217fed468fc2025655990d2d178de4664e3d85756d640ad4df09549fd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "54a4f0c217fed468fc2025655990d2d178de4664e3d85756d640ad4df09549fd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "54a4f0c217fed468fc2025655990d2d178de4664e3d85756d640ad4df09549fd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "716998fe1ee9a1f330d08ff841abe2704d40da5bda896ad9c79da9404dbfe00a"
    sha256 cellar: :any,                 x86_64_linux:      "f47a905716376361817b6d9afd850d1a9e7a3700bbde96aaae75443e20f36a90"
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
