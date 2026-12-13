class LaceworkCli < Formula
  desc "CLI for managing Lacework"
  homepage "https://github.com/lacework/go-sdk"
  url "https://github.com/lacework/go-sdk.git",
      tag:      "v2.24.0",
      revision: "183f4f733737551ab968c6d41a5488a92b683a00"
  license "Apache-2.0"
  head "https://github.com/lacework/go-sdk.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b9b7ef112fe5caf20c18d0d3235b69590c65c38b6c68578db2fbe17eb95dc08e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "72a82c5f712b54f55bf68f31b7a5928c080feb47bc3f94acec7276aa4b0ad40f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "72a82c5f712b54f55bf68f31b7a5928c080feb47bc3f94acec7276aa4b0ad40f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "72a82c5f712b54f55bf68f31b7a5928c080feb47bc3f94acec7276aa4b0ad40f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "12323dcb312a9f196ce1ebe75c52cbb5e14e5e14fc311f2cb74dadaa2b082735"
    sha256 cellar: :any,                 x86_64_linux:      "cd8fdfa4113cf5e87a1305ca3d4e8eebebcd1719fe75da8e8efd50ee2c0da305"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/lacework/go-sdk/v2/cli/cmd.Version=#{version}
      -X github.com/lacework/go-sdk/v2/cli/cmd.GitSHA=#{Utils.git_head}
      -X github.com/lacework/go-sdk/v2/cli/cmd.HoneyDataset=lacework-cli-prod
      -X github.com/lacework/go-sdk/v2/cli/cmd.BuildTime=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(output: bin/"lacework", ldflags:), "./cli"

    generate_completions_from_executable(bin/"lacework", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lacework version")

    output = shell_output("#{bin}/lacework configure list 2>&1", 1)
    assert_match "ERROR unable to load profiles. No configuration file found.", output
  end
end
