class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.140.1.tar.gz"
  sha256 "29880a88352d2e3472514a927c2c7b03626dbd0526b8ace4b15716a9b60e4a18"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e1aa1fd77cc852bb5d618e83cc230f6bdb2a4c89d4d2fde026d17b459a8b81a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0c78b0703d64db08844583e995017c752896d6d094b6046527ff3d304a829237"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0c78b0703d64db08844583e995017c752896d6d094b6046527ff3d304a829237"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c78b0703d64db08844583e995017c752896d6d094b6046527ff3d304a829237"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ee15731c9452e5936c8d1ced6538b44332e91dc68480c959310f75afdcc4fe26"
    sha256 cellar: :any,                 x86_64_linux:      "67cd607ce9986d5ccff89d16d94f9dac9520a0f6073204c41154b1d9d2146fef"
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
