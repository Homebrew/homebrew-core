class ChainloopCli < Formula
  desc "CLI for interacting with Chainloop"
  homepage "https://docs.chainloop.dev"
  url "https://github.com/chainloop-dev/chainloop/archive/refs/tags/v1.142.2.tar.gz"
  sha256 "163820c9bedff67313bbe319e788602f24fa8739e18f2c6f55d5ef58116a1cc7"
  license "Apache-2.0"
  head "https://github.com/chainloop-dev/chainloop.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fe8dc4d94d5cdd8b531c9c43546e68fe87dbcda9b83daf02cba98925037995b4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9ecf133ba96d187255c23641b5b0554ea41c1cee55e0ecedeb4c9666033b277d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9ecf133ba96d187255c23641b5b0554ea41c1cee55e0ecedeb4c9666033b277d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9ecf133ba96d187255c23641b5b0554ea41c1cee55e0ecedeb4c9666033b277d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "38f0ea4e295a864f7df717364a38461a8b0b0e87df20fbe5acbe9b3b5f657d13"
    sha256 cellar: :any,                 x86_64_linux:      "88d82e37805d51b4e142736cfa41e7479c74dc794b8a993c30cb756ae716684e"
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
