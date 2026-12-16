class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.142.1.tar.gz"
  sha256 "d5df90b7f4dca2f1852776a07fdd7213ffbae1ddd39918f906228a92f25c4ed4"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b42d200f635f11155d70e6e8ee24c0fcc47d0275ce40e3e46715c292b8d2be57"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "595a5b962ea9260e82ce6a4faff548d17256e995e89fde32bb70b6124c476811"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "595a5b962ea9260e82ce6a4faff548d17256e995e89fde32bb70b6124c476811"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "595a5b962ea9260e82ce6a4faff548d17256e995e89fde32bb70b6124c476811"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c0f085df700817be61be74e7aa23e9964a2020eecf9cb0c073c08e340900dbd7"
    sha256 cellar: :any,                 x86_64_linux:      "7a4f96d40ef5bb08f404368799be10235280ddc3257e333c45cf4031de749622"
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
