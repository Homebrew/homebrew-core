class Glooctl < Formula
  desc "Envoy-Powered API Gateway"
  homepage "https://docs.solo.io/gloo-edge/main/reference/cli/glooctl/"
  url "https://github.com/solo-io/gloo/archive/refs/tags/v1.22.11.tar.gz"
  sha256 "86cc193c238c6e208b0ec37cac4ee84e5f2be22f8799739180e01e4fcd145705"
  license "Apache-2.0"
  head "https://github.com/solo-io/gloo.git", branch: "main"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubReleases` strategy.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "f4cfe07af9fbc63cedced9d41980b47449a9376cb23f6b724fd6ddbe8e83b91a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "56ead759a9e8e5e74144b624738c2b5156dd8636ace17a00795e4678097ceef6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0e6dea3c00f790603edc9aa11683d49e0b98f37c891531fd2d81fa6259f026a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "69add6f923c472cbbbc8c6ef5137559d9755c38c7253101a37c8be719b4a510e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f4b0a1d41c1f931fdbc73db18f897e75ea67293a13c21a06f1e7f29f8cffbd60"
    sha256 cellar: :any,                 x86_64_linux:      "be0876d63d61a7fbadfd03a472dfbcb19744b1601f390c7ac4f7ac196c6e1f95"
  end

  deprecate! date: "2026-12-31", because: :deprecated_upstream
  disable! date: "2027-12-31", because: :deprecated_upstream

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "--X github.com/solo-io/gloo/pkg/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./projects/gloo/cli/cmd"

    generate_completions_from_executable(bin/"glooctl", "completion", shells: [:bash, :zsh])
  end

  test do
    output = shell_output("#{bin}/glooctl 2>&1")
    assert_match "glooctl is the unified CLI for Gloo.", output

    output = shell_output("#{bin}/glooctl version -o table 2>&1")
    assert_match "Client version: #{version}", output
    assert_match "Server: version undefined", output

    # Should error out as it needs access to a Kubernetes cluster to operate correctly
    output = shell_output("#{bin}/glooctl get proxy 2>&1", 1)
    assert_match "failed to create kube client", output
  end
end
