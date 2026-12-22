class Mesheryctl < Formula
  desc "Command-line utility for Meshery, the cloud native management plane"
  homepage "https://meshery.io"
  url "https://github.com/meshery/meshery.git",
      tag:      "v1.0.88",
      revision: "a531bd5c6e20b9f816cae9c0f37f86ddefdfc26b"
  license "Apache-2.0"
  head "https://github.com/meshery/meshery.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "46d5a96cb6661f7f380b5d004437a9a9116a858d1324949000f2143087266048"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5d8218d2fae2ff2a515e0a3254d4c02e4e19cecd6308e4a8f1b567fb7508ba0a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7b9369887eaade7e1936db1aa5e3f8b5fa1e337c92cc0fe790229c906b0d463b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "04c5f79842706595a53a1f16cb63cff6bb834121aad3f2dff623258cfeeb7f91"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "82301781f9e60dfca5bb2e01d12b2960825a6f8cc2da97b93f35b1c5e5883b41"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b2c5694aa6f25a342f3319baae8af2fe51dc35c7a85a66e0719417c51d6b4dd3"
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
