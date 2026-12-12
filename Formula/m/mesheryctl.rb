class Mesheryctl < Formula
  desc "Command-line utility for Meshery, the cloud native management plane"
  homepage "https://meshery.io"
  url "https://github.com/meshery/meshery.git",
      tag:      "v1.0.87",
      revision: "258414fafb9c55a4fc09b974be10a1a78a6cb58b"
  license "Apache-2.0"
  head "https://github.com/meshery/meshery.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "d6c3b8721c8fba0ad455a14929e6e1bf75330a38dec26fbd65dd55c443e6eb64"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4afd188edcc0e54bc660dc7f19f772e62e8071409462b0df4d542c237d7ae4b3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "819e9f3018c6fe15c7530fe6204286e1a3956f8dbeceb54cdd1986ca0deac6d6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f38504eceda07298746300a8d3fc67adc70f8145a2e0f58cb1c352377a544bc6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1c3d4cbda0c872f173a72db60a5cfc3d9fce0bdbd08cd70cfd1befb3bf44703c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "44024831cf46a2c02f4162393719b29d30dfb12e11328ed63b64ca402484457f"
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
