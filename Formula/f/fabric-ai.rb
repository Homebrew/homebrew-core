class FabricAi < Formula
  desc "Open-source framework for augmenting humans using AI"
  homepage "https://github.com/danielmiessler/fabric"
  url "https://github.com/danielmiessler/fabric/archive/refs/tags/v1.4.623.tar.gz"
  sha256 "6b339bd00844ed91f767f8105ad95029fff129b018962e1f9222f51edceb569e"
  license "MIT"
  head "https://github.com/danielmiessler/fabric.git", branch: "main"

  bottle do
    manifest_sha256 "1346dd3af4a1c02866f2ea85a0db55d6c61ef3685b85fe339e229296156730f8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "edaf47c4be44a97302b0c08ee300f94591fb7a5ffe044fb8ad836742831fc639"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "edaf47c4be44a97302b0c08ee300f94591fb7a5ffe044fb8ad836742831fc639"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "edaf47c4be44a97302b0c08ee300f94591fb7a5ffe044fb8ad836742831fc639"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c856b2d567bfc3101fd3f0ab90bc822295b789c92cfb95c88f1addcbec7eb7b2"
    sha256 cellar: :any,                 x86_64_linux:      "63c7f1cfdc2fcfeb768c05af7accb242c4c8cdc8dab5b5de6f04fa8a06f88c56"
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
