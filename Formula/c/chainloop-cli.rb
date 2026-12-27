class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.143.0.tar.gz"
  sha256 "5e185af9bb334aaf8ddeeeedd46a66d6150380c8a4a4b2057d5e5da382de2658"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "72486c88eee2d939db8ef32281df51a4a0874c3803ff1d0a943660391683e150"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ccd94806f572a360e55fa164e11fe5ca6ab3766d456094e454c7cff3d58e7ffe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ccd94806f572a360e55fa164e11fe5ca6ab3766d456094e454c7cff3d58e7ffe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ccd94806f572a360e55fa164e11fe5ca6ab3766d456094e454c7cff3d58e7ffe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b97915c7e8e9856c168146558e66db563d8fd8f7a733034c8ee609ed9027205"
    sha256 cellar: :any,                 x86_64_linux:      "888c48ca1876cff2b8c79018a70eec85fcd66b41f215025a548a0f762992ed9f"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/chainloop-dev/chainloop/app/cli/cmd.Version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"chainloop"), "./app/cli"

    generate_completions_from_executable(bin/"chainloop", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/chainloop version 2>&1")

    output = shell_output("#{bin}/chainloop artifact download 2>&1", 1)
    assert_match "chainloop auth login", output
  end
end
