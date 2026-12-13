class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.604.tar.gz"
  sha256 "15889f099cdad86a0dae7cc18652d4f360479182ad5269d3ad5d4a4363c149af"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "8e7a9310ccd668b2ad2a57992a74258dc590c00f898ada928537bc73529b8918"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6d73549579cb07874c5043fa3c7e0163b5653bda972ac526ed1858c99c3ad6d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6d73549579cb07874c5043fa3c7e0163b5653bda972ac526ed1858c99c3ad6d5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6d73549579cb07874c5043fa3c7e0163b5653bda972ac526ed1858c99c3ad6d5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f3058dff620c518def4f8f2cc5d5ae054f4b27754d927fb50444c695c124e241"
    sha256 cellar: :any,                 x86_64_linux:      "9ef250f3b3da0526dbfaca882d8f4385c3889d108c6c1a00b2effd2955457fe0"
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
