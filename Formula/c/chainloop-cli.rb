class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.142.4.tar.gz"
  sha256 "e23ef9c4ac57fa5004e217dfd0051c525fcbf00a5646a9bdc943fe77a329b57d"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c8d1bd9755165a44b887e71f4f5ab9829b163f32d4020b818a63c4a740d8c6dd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8c11b2a2917ad2c00d14983090ec001c629c5cdd2e474c17aa8ccfa765a0a5cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c11b2a2917ad2c00d14983090ec001c629c5cdd2e474c17aa8ccfa765a0a5cc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c11b2a2917ad2c00d14983090ec001c629c5cdd2e474c17aa8ccfa765a0a5cc"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "21496a58893d5ab36c3f31ca48791231c71bee112a10b4bc716e75107590f321"
    sha256 cellar: :any,                 x86_64_linux:      "d2ed4d39028e4e749f3826c80deea032642e43258c81b63dc3e19c03d272650e"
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
