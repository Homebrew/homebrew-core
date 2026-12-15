class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.142.0.tar.gz"
  sha256 "07dee71794ff3f3bf0a6af9f637d30d3258d95b6450b0fc5e5411b52a5938b45"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bb450bf755c40c1b90e7b46f1d2e7cd8e24340e523ae758810b3feef16236fa3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "719bf11605bba850fb90796c102eaa894a1b20ce4068b32601c04489543569ff"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "719bf11605bba850fb90796c102eaa894a1b20ce4068b32601c04489543569ff"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "719bf11605bba850fb90796c102eaa894a1b20ce4068b32601c04489543569ff"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0130415bc34811ff320901901f01de2c22fd70b96a7ee46ff1bec66d31217f38"
    sha256 cellar: :any,                 x86_64_linux:      "54e1865867c56c0081b5ebb722358a7d57fc805cc3d6535da1da7f6279026c21"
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
