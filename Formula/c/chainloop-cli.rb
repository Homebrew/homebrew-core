class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.141.2.tar.gz"
  sha256 "f33b8410704e2ea6adbae9783859d995982f17f3f1b845e1a1912aa580a9dae4"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f1a8c0caddb40a80d91b20b17e25ffd8869cf1ab93b44faaeeec8a6abf4ac1d3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0cb24c0962bf25c3ceaef4a303ee139d8581a66ddcf190a7eb064fe4a31225a2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0cb24c0962bf25c3ceaef4a303ee139d8581a66ddcf190a7eb064fe4a31225a2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0cb24c0962bf25c3ceaef4a303ee139d8581a66ddcf190a7eb064fe4a31225a2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1d4deaf357d1ae5eef462302d028ef29ec1053d60d356dd01273c3b775ea5abc"
    sha256 cellar: :any,                 x86_64_linux:      "0da45364a1dd00697351cd63f200c51f1b873cc94d0ff7e233b32b2bf15da8ae"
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
