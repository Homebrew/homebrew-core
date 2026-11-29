class Mesheryctl < Formula
  desc "Command-line utility for Meshery, the cloud native management plane"
  homepage "https://meshery.io"
  url "https://github.com/meshery/meshery.git",
      tag:      "v1.0.84",
      revision: "e57f61628afbc00b551debcd0f70c64899f78deb"
  license "Apache-2.0"
  head "https://github.com/meshery/meshery.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "2bf5d1e6c2177068f8482dffc0f3a22fb88a6d70d7f37e353cad9b728ee565ee"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c12476219e79573622ef37a9c7bdebb4d6d1c4eaf632f7bdbf7b674b81895655"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e805b885ea3ece5f78461f463dc80bbc53031a62165fcf08f30673de31f151ef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "312a151b67c6dca786e7cf04a711ae395975340a67d8f32432a8d7348986d802"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "61e7fc600e5391c872a668ab573ee0779d313671253863a1169d0746184404d3"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "34d2b611a5f9b9e91ced299462960421c056c213029f16be3ecdefc6f11ed8e5"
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
