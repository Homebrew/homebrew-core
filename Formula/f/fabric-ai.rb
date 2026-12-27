class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.668.tar.gz"
  sha256 "2d69c3436219eaf513d99769e226060ddf54266afe1280ca31a09f80f747c1d8"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "5da2bca43970049899fed79ba874c2745e418e0c694c0f9339e7053c40c330c9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b72c895f00d13c02505fca1c7a14e6ced089712775274242997f52e20c738ef8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b72c895f00d13c02505fca1c7a14e6ced089712775274242997f52e20c738ef8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b72c895f00d13c02505fca1c7a14e6ced089712775274242997f52e20c738ef8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2ef72019b1772661df4a10e1e63e5fa58c32d26f3291ced1a66710082be033ea"
    sha256 cellar: :any,                 x86_64_linux:      "64e2190d88e63b964e1d0f78a59423d280d1497f997f5db4b85c7c1b0009fafc"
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
