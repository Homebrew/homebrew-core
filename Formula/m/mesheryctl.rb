class Mesheryctl < Formula
  desc "Command-line utility for Meshery, the cloud native management plane"
  homepage "https://meshery.io"
  url "https://github.com/meshery/meshery.git",
      tag:      "v1.0.86",
      revision: "1bf04ba181f772e73adf3faec93e85b95ccaccfd"
  license "Apache-2.0"
  head "https://github.com/meshery/meshery.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "29c16919ac562fc60bfefb83480eae787b76a7043230e01226326832a7cca6f4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b1efeff9e73e0ae3721ec26a62f15201f45d0e28deb43765cdf69b34b669c7c7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6ab2b1f551ea5e75611c05645c1cf0ff8f6e92cfb5f4ae02b321ac77ec09453"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "06ebafbfcfdf9b3cb7fa96e331ecd04f76f560f3821feee5e63e0d8247597d8f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a439d720a84e87d88537bd0f48520a267aae23dfafb2f01b1f7bf88f45cf94d6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "029fe172d7773b847df11bfd9b4bbe85ca1b0362098c7e1def533e8355c46d39"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0" if OS.linux?

    ldflags = %W[
      -X github.com/meshery/meshery/mesheryctl/internal/cli/root/constants.version=v#{version}
      -X github.com/meshery/meshery/mesheryctl/internal/cli/root/constants.commitsha=#{Utils.git_short_head}
      -X github.com/meshery/meshery/mesheryctl/internal/cli/root/constants.releasechannel=stable
    ]

    system "go", "build", *std_go_args(ldflags:), "./mesheryctl/cmd/mesheryctl"

    generate_completions_from_executable(bin/"mesheryctl", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mesheryctl version 2>&1")
    assert_match "Channel: stable", shell_output("#{bin}/mesheryctl system channel view 2>&1")

    # Test kubernetes error on trying to start meshery
    assert_match "The Kubernetes cluster is not accessible.", shell_output("#{bin}/mesheryctl system start 2>&1", 1)
  end
end
