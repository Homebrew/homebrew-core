class LaceworkCli < Formula
  desc "CLI for managing Lacework"
  homepage "https://github.com/lacework/go-sdk"
  url "https://github.com/lacework/go-sdk.git",
      tag:      "v2.25.0",
      revision: "0fa14452fffb8f85450abd3d5b9dc7c5c4de1285"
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
    manifest_sha256 "ef67703cfff93f0397f9bedc3b0efe496e4b6c449c2833a79956c93a1b348782"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1e902c67a4181c8a717c00f38eca1b2973acafd808ebb944f08b46e34a161a29"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1e902c67a4181c8a717c00f38eca1b2973acafd808ebb944f08b46e34a161a29"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1e902c67a4181c8a717c00f38eca1b2973acafd808ebb944f08b46e34a161a29"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fe1ac210bc57e5ff2d02850602baaa3db9b444ab73f0ee6cac95b1421b67a92f"
    sha256 cellar: :any,                 x86_64_linux:      "6fb007862aa68ddcb2f9baa1f7f4351ca0c6470bb0f881dcbba8d749a7acf4d0"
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
