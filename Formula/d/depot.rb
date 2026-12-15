class Depot < Formula
  desc "Build your Docker images in the cloud"
  homepage "https://depot.dev/"
  url "https://github.com/depot/cli/archive/refs/tags/v2.103.49.tar.gz"
  sha256 "c3c4cfa8d7db4de1a182b2738b922c2f59124a4b87a54b68add8e847eccaf71e"
  license "MIT"
  head "https://github.com/depot/cli.git", branch: "main"

  # Upstream sometimes creates a tag with a stable version format but does not
  # create a release on GitHub.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "32905c124277c3e8f75b94c7105d819a374b881f750bd4c9ed198c46862b3601"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "92393f9a7b3fd74eedcb1276a49f78047f8e2f964da68638d5f294b30d4e3da7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "92393f9a7b3fd74eedcb1276a49f78047f8e2f964da68638d5f294b30d4e3da7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "92393f9a7b3fd74eedcb1276a49f78047f8e2f964da68638d5f294b30d4e3da7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6f7937f0f9957b000524c4a10b6babe3af8801250f1f57c5f71d962c5a0a5715"
    sha256 cellar: :any,                 x86_64_linux:      "d1f668663bfe8d74b83f8ac2e13254ac7dbb67b40ade915c2f157d4dea4c6804"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/depot/cli/internal/build.Version=#{version}
      -X github.com/depot/cli/internal/build.Date=#{time.iso8601}
      -X github.com/depot/cli/internal/build.SentryEnvironment=release
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/depot"

    generate_completions_from_executable(bin/"depot", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/depot --version")
    output = shell_output("#{bin}/depot list builds 2>&1", 1)
    assert_match "unknown project ID", output
  end
end
