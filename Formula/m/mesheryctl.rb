class Mesheryctl < Formula
  desc "Command-line utility for Meshery, the cloud native management plane"
  homepage "https://meshery.io"
  url "https://github.com/meshery/meshery.git",
      tag:      "v1.0.85",
      revision: "f866a828070c53bbfaa65877c1598dab946d6d39"
  license "Apache-2.0"
  head "https://github.com/meshery/meshery.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "6cf310703f0c3a9f4459e0506c81108f916d3a6635f1277312d48aec51f30b52"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "48b709fb98c04280c08f6d7c97eeab858fe5287ab7985bee3654b37ec1d83edd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b203076d54140d5186474220cbea7bd68513632ff2d6e97689f59117943483f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7c6e707933c6b5d5b3618324bd5f501479011e40b9c4fc5126a2136ed2cbd754"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9f504caa47a1f027a427de12ae75ca2a5bb96d16e489f3e22000e7c5b3aea11c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "957135bd393445231acda985c22c7eb0e53752c884019e475a585c0a4a3c933c"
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
