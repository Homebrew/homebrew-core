class Oasis < Formula
  desc "CLI for interacting with the Oasis Protocol network"
  homepage "https://github.com/oasisprotocol/cli"
  url "https://github.com/oasisprotocol/cli/archive/refs/tags/v0.26.0.tar.gz"
  sha256 "1fee72beb20d41341061f1433294da1bb4476d390b6da88efecbbca8e43ae650"
  license "Apache-2.0"
  head "https://github.com/oasisprotocol/cli.git", branch: "master"

  bottle do
    manifest_sha256 "6defcb68d19714ec12edf091e9b12d3feb1540bb91094d713b2c60aa358c1a79"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd1609595df6e4ea9dca1951365c4649f7d16dbdc73d21cf3440ff9153979c1b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ba1745b8af59b36920131a1f6db90753d0183d98b4ce64c702f67a715659927c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c731aa1c08bb0810c8694bcda069f84ee2d744bfd8d537687545f798a37b7c91"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4ee36175efc9c5dfc4107bddcf1d46cad030b05fe4e4820322097306695c5d04"
    sha256 cellar: :any,                 x86_64_linux:      "add5323883ad55850b8fc4f54e8c9cae2e0626134b92905fa2a724df4a608dc2"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/oasisprotocol/cli/version.Software=#{version}
      -X github.com/oasisprotocol/cli/cmd.DisableUpdateCmd=true
    ]

    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"oasis", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oasis --version")
    assert_match "CLI for interacting with the Oasis network", shell_output("#{bin}/oasis --help")
    assert_match "Error: unknown command \"update\" for \"oasis\"", shell_output("#{bin}/oasis update 2>&1", 1)
    assert_match "Error: no address given and no wallet configured", shell_output("#{bin}/oasis account show 2>&1", 1)
  end
end
