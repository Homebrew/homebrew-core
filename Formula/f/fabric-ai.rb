class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.602.tar.gz"
  sha256 "f05ca96ae517ca64193672b6ddeb45fcc93d8c550d2b7a069e0e80dfd2d70810"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "d53ca835de140b289e80adb9c2c59937e4f1fa0ab2a2ae17fef61a989139bf29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "adb35b51e3da4c82152e7707c1737fd1261f4b181d834e1c8ce7466131f99400"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "adb35b51e3da4c82152e7707c1737fd1261f4b181d834e1c8ce7466131f99400"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "adb35b51e3da4c82152e7707c1737fd1261f4b181d834e1c8ce7466131f99400"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "edc6f023097cbf97fa5a1b3bb9e3c55b5970b38f5945febbc2393b750df04b0d"
    sha256 cellar: :any,                 x86_64_linux:      "ce7aaa972a76555f73e79d8a16e6c7434063fde8daa9002c6ceda22448513e46"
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
